import 'dart:async';

import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/main.dart';
import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/screens/catalog_screen.dart';
import 'package:ecotur_app/screens/checkout_screen.dart';
import 'package:ecotur_app/screens/details_screen.dart';
import 'package:ecotur_app/screens/reservation_detail_screen.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/utils/currency_formatter.dart';
import 'package:ecotur_app/utils/date_formatter.dart';
import 'package:ecotur_app/utils/labels.dart';
import 'package:ecotur_app/widgets/catalog/booking_card.dart';
import 'package:ecotur_app/widgets/common/app_error_state.dart';
import 'package:ecotur_app/widgets/common/app_footer.dart';
import 'package:ecotur_app/widgets/reservations/payment_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_viewmodel_test.dart' show packageWith;
import 'checkout_viewmodel_test.dart'
    show answered, checkoutJson, checkoutUrl, rejected, reservationJson;
import 'models_test.dart' show paymentJson;
import 'payment_viewmodel_test.dart' show listedReservation;
import 'reservation_detail_viewmodel_test.dart'
    show cancellableJson, cancelledJson, ownReservationJson;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

// The whole application is mounted, with its theme and its real route
// table, on the page that books and pays. The services are doubled; the
// session is a real one of its own, signed in as each test says.

void main() {
  /// The package to book, which has no photos: a widget test downloads
  /// none.
  const packageId = 8;

  /// The id of the reservation the API creates.
  const reservationId = 77;

  /// A day the package can be booked for: ten days from now, as a calendar
  /// day.
  final today = DateTime.now();
  final day = DateTime(today.year, today.month, today.day + 10);

  late MockCatalogService catalog;
  late MockReservationService reservations;
  late MockUrlOpenerService urlOpener;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    catalog = MockCatalogService();
    reservations = MockReservationService();
    urlOpener = MockUrlOpenerService();

    when(catalog.fetchServices()).thenAnswer(
      (_) async => [packageWith(id: packageId, category: 'agroturismo')],
    );
    when(
      catalog.fetchAvailability(any, any, any),
    ).thenAnswer((_) async => [day]);
    // Unless a test says otherwise, the API creates the reservation, gives
    // its checkout and the payment page opens.
    when(
      reservations.createReservation(any, any),
    ).thenAnswer((_) async => answered(reservationJson()));
    when(
      reservations.createPayment(any),
    ).thenAnswer((_) async => answered(checkoutJson()));
    when(urlOpener.open(any)).thenAnswer((_) async => true);
  });

  /// Mounts the application at [address], on a [window] that is a desktop
  /// unless a test says otherwise, with its doubles and a session of its own
  /// signed in with [role].
  Future<void> openAt(
    WidgetTester tester,
    String address, {
    String role = 'tourist',
    Size window = const Size(1280, 800),
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.defaultRouteNameTestValue = address;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    final session = SessionService();
    await session.establishSession(tokenWith({'role': role}));

    await tester.pumpWidget(
      EcoturApp(
        services: AppServices(
          session: session,
          catalogService: catalog,
          reservationService: reservations,
          urlOpenerService: urlOpener,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens the page that confirms the reservation of the package for the
  /// day, as a tourist.
  Future<void> openCheckout(WidgetTester tester) =>
      openAt(tester, AppRoutes.packageCheckout(packageId, day));

  /// Brings [control] into the window, taps it and lets the page come to
  /// rest.
  Future<void> tapOn(WidgetTester tester, Finder control) async {
    await tester.ensureVisible(control);
    // The page is laid out again where it scrolled to before it is tapped.
    await tester.pump();
    await tester.tap(control);
    await tester.pumpAndSettle();
  }

  /// Taps the control with [key] and lets the page come to rest.
  Future<void> tap(WidgetTester tester, String key) =>
      tapOn(tester, find.byKey(Key(key)));

  /// Makes the API list [unpaid] when the unpaid reservations of the
  /// tourist are asked for.
  void unpaidOnesAre(List<Reservation> unpaid) {
    when(
      reservations.fetchMine(group: 'all', status: 'pending'),
    ).thenAnswer((_) async => unpaid);
  }

  /// Makes the API answer [reservation] when one is asked for by its id;
  /// `null` when the tourist has none with it.
  void reservationAskedForIs(Reservation? reservation) {
    when(reservations.fetchOneOfMine(any)).thenAnswer((_) async => reservation);
  }

  /// The address the router is at.
  String address(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(CatalogScreen, skipOffstage: false)),
  ).state.uri.toString();

  /// Every address the browser is told from now on, and whether it takes the
  /// entry of the history it is in instead of a new one.
  List<(String, bool)> addressesToldToTheBrowser(WidgetTester tester) {
    final messenger = tester.binding.defaultBinaryMessenger;
    final told = <(String, bool)>[];
    messenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method == 'routeInformationUpdated') {
        final arguments = call.arguments as Map<Object?, Object?>;
        told.add((arguments['uri']! as String, arguments['replace']! as bool));
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.navigation, null),
    );
    return told;
  }

  /// Whether the button with [key] takes a tap.
  bool isEnabled(WidgetTester tester, String key) =>
      tester
          .widget<ButtonStyleButton>(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.bySubtype<ButtonStyleButton>(),
            ),
          )
          .onPressed !=
      null;

  group('booking', () {
    testWidgets('the page shows what is being booked: the package, the day, '
        'the people and the price', (tester) async {
      await openCheckout(tester);

      final summary = find.byKey(const Key('checkout_summary'));
      Finder inSummary(String text) =>
          find.descendant(of: summary, matching: find.text(text));

      // The name is the one the API gave; the rest is read through the
      // same functions the page uses, not as written words.
      expect(inSummary('Paquete $packageId'), findsOneWidget);
      expect(inSummary(formatLongDate(day)), findsOneWidget);
      expect(inSummary(partySizeLabel(4)!), findsOneWidget);
      expect(inSummary(formatCop(85000)), findsOneWidget);
      expect(find.byKey(const Key('checkout_confirm')), findsOneWidget);
      verifyNever(reservations.createReservation(any, any));
    });

    testWidgets('confirming creates the reservation once, and the button '
        'takes no tap while the request lasts', (tester) async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservations.createReservation(any, any),
      ).thenAnswer((_) => answer.future);
      await openCheckout(tester);
      expect(isEnabled(tester, 'checkout_confirm'), isTrue);

      await tester.tap(find.byKey(const Key('checkout_confirm')));
      await tester.pump();

      expect(isEnabled(tester, 'checkout_confirm'), isFalse);
      await tester.tap(
        find.byKey(const Key('checkout_confirm')),
        warnIfMissed: false,
      );
      await tester.pump();
      verify(reservations.createReservation(packageId, day)).called(1);

      answer.complete(answered(reservationJson()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('checkout_confirm')), findsNothing);
    });

    testWidgets('a 409 paints the message of the API and asks for no '
        'payment', (tester) async {
      when(reservations.createReservation(any, any)).thenAnswer(
        (_) async =>
            rejected('Ya tienes una reserva para esa fecha.', statusCode: 409),
      );
      unpaidOnesAre([]);
      await openCheckout(tester);

      await tap(tester, 'checkout_confirm');

      expect(
        find.text('Ya tienes una reserva para esa fecha.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout_confirm')), findsOneWidget);
      expect(find.byType(PaymentPanel), findsNothing);
      verifyNever(reservations.createPayment(any));
    });

    testWidgets('a 409 with an unpaid reservation leaves the message of the '
        'API and a single button, which opens that reservation', (
      tester,
    ) async {
      when(reservations.createReservation(any, any)).thenAnswer(
        (_) async =>
            rejected('Tienes una reserva pendiente de pago.', statusCode: 409),
      );
      final unpaid = listedReservation('pending', id: 41);
      unpaidOnesAre([unpaid]);
      reservationAskedForIs(unpaid);
      await openCheckout(tester);

      await tap(tester, 'checkout_confirm');

      expect(
        find.text('Tienes una reserva pendiente de pago.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('checkout_open_reservation')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('checkout_confirm')), findsNothing);
      expect(find.byKey(const Key('checkout_change_date')), findsNothing);

      await tap(tester, 'checkout_open_reservation');

      expect(address(tester), AppRoutes.reservation(41));
      expect(find.byType(ReservationDetailScreen), findsOneWidget);
      verify(reservations.fetchOneOfMine(41)).called(1);
    });

    testWidgets('a 422 paints the message of the API and leads back to the '
        'package to choose another day', (tester) async {
      when(reservations.createReservation(any, any)).thenAnswer(
        (_) async => rejected('La fecha no está disponible.', statusCode: 422),
      );
      await openCheckout(tester);

      await tap(tester, 'checkout_confirm');

      expect(find.text('La fecha no está disponible.'), findsOneWidget);
      expect(find.byKey(const Key('checkout_confirm')), findsNothing);

      await tap(tester, 'checkout_change_date');

      expect(address(tester), AppRoutes.package(packageId));
      expect(find.byType(CheckoutScreen), findsNothing);
      expect(find.byType(DetailsScreen), findsOneWidget);
    });

    testWidgets('one tap creates the reservation, asks for its payment and '
        'hands over the exact address of the payment page, once each, on '
        'the page of the reservation', (tester) async {
      await openCheckout(tester);

      await tap(tester, 'checkout_confirm');

      verify(reservations.createReservation(packageId, day)).called(1);
      verify(reservations.createPayment(reservationId)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(address(tester), AppRoutes.reservation(reservationId));
      expect(find.byKey(const Key('reservation_detail')), findsOneWidget);
      expect(find.byType(CheckoutScreen), findsNothing);
      // The API gave it when it created it.
      verifyNever(reservations.fetchOneOfMine(any));
    });

    testWidgets('once confirmed, the page of the reservation takes the entry '
        'of the browser, and opening that address again neither asks for '
        'another payment nor opens anything', (tester) async {
      await openCheckout(tester);
      final told = addressesToldToTheBrowser(tester);

      await tap(tester, 'checkout_confirm');

      expect(told, [(AppRoutes.reservation(reservationId), true)]);
      verify(reservations.createPayment(reservationId)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);

      // The browser loads the address from scratch, as when it comes back
      // from the payment page.
      await tester.pumpWidget(const SizedBox.shrink());
      reservationAskedForIs(listedReservation('pending'));
      await openAt(tester, told.single.$1);

      expect(find.byKey(const Key('reservation_detail')), findsOneWidget);
      expect(isEnabled(tester, 'payment_request'), isTrue);
      verify(reservations.fetchOneOfMine(reservationId)).called(1);
      verifyNever(reservations.createPayment(any));
      verifyNever(urlOpener.open(any));
    });

    testWidgets('whoever leaves before the API answers is not taken to '
        'pay', (tester) async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservations.createReservation(any, any),
      ).thenAnswer((_) => answer.future);
      await openCheckout(tester);
      await tester.tap(find.byKey(const Key('checkout_confirm')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('checkout_back')));
      // The answer arrives while the page is still on its way out.
      await tester.pump();
      expect(find.byType(CheckoutScreen), findsOneWidget);
      answer.complete(answered(reservationJson()));
      await tester.pumpAndSettle();

      expect(address(tester), AppRoutes.package(packageId));
      expect(find.byType(DetailsScreen), findsOneWidget);
      verifyNever(reservations.createPayment(any));
      verifyNever(urlOpener.open(any));
    });

    testWidgets('from the page of the package, "Reservar" with a day chosen '
        'opens the confirmation of that day', (tester) async {
      await openAt(tester, AppRoutes.package(packageId));

      await tapOn(tester, find.byKey(ValueKey<DateTime>(day)));
      await tap(tester, 'booking_submit');

      expect(address(tester), AppRoutes.packageCheckout(packageId, day));
      expect(find.byType(CheckoutScreen), findsOneWidget);
      verifyNever(reservations.createReservation(any, any));
    });

    testWidgets('an administrator gets no button to book on the page of '
        'the package, and is told why', (tester) async {
      await openAt(tester, AppRoutes.package(packageId), role: 'admin');

      expect(find.byKey(const Key('booking_submit')), findsNothing);
      expect(find.byKey(const Key('booking_blocked')), findsOneWidget);
    });
  });

  group('booking on a phone', () {
    const window = Size(375, 812);
    final bar = find.byType(BookingBar);
    final foot = find.byType(AppFooter);

    /// Opens the page of the package on the phone.
    Future<void> openPackage(WidgetTester tester) =>
        openAt(tester, AppRoutes.package(packageId), window: window);

    testWidgets('the bar is at the bottom of the window at the top of the '
        'page, and at its end it is on top of the foot', (tester) async {
      await openPackage(tester);

      expect(tester.getRect(bar).bottom, window.height);
      expect(
        find.byKey(const Key('booking_submit')).hitTestable(),
        findsOneWidget,
      );

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, -5000),
        9000,
      );
      await tester.pumpAndSettle();

      // The end of the page: the whole foot is in view, and the bar ends
      // where the foot starts, after the last line of the content.
      expect(tester.getRect(foot).bottom, window.height);
      expect(tester.getRect(bar).bottom, tester.getRect(foot).top);
      expect(
        tester.getRect(bar).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(BookingDates, skipOffstage: false)).bottom,
        ),
      );
      expect(find.byKey(const Key('booking_submit')), findsOneWidget);
    });

    testWidgets('the date of the bar brings the days into view over it, and '
        '"Reservar" with a day chosen opens the confirmation', (tester) async {
      await openPackage(tester);

      await tester.tap(find.byKey(const Key('booking_bar_dates')));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byType(BookingDates)).bottom,
        lessThanOrEqualTo(tester.getRect(bar).top),
      );

      // Tapped where they are, without scrolling: both are within reach.
      await tester.tap(find.byKey(ValueKey<DateTime>(day)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('booking_submit')));
      await tester.pumpAndSettle();

      expect(address(tester), AppRoutes.packageCheckout(packageId, day));
      expect(find.byType(CheckoutScreen), findsOneWidget);
    });
  });

  group('paying', () {
    /// Opens the confirmation and creates the reservation.
    Future<void> confirmReservation(WidgetTester tester) async {
      await openCheckout(tester);
      await tap(tester, 'checkout_confirm');
    }

    testWidgets('with the payment page open the page keeps the total and '
        'the way to open it again, and confirms nothing', (tester) async {
      await confirmReservation(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('reservation_data')),
          matching: find.text(formatCop(85000)),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('payment_opened')), findsOneWidget);
      expect(find.byKey(const Key('payment_confirmed')), findsNothing);

      await tap(tester, 'payment_reopen');

      verify(urlOpener.open(checkoutUrl)).called(2);
      verify(reservations.createReservation(any, any)).called(1);
    });

    testWidgets('when the payment page does not open the page says so and '
        'the button stays', (tester) async {
      when(urlOpener.open(any)).thenAnswer((_) async => false);

      await confirmReservation(tester);

      expect(find.byKey(const Key('payment_open_failed')), findsOneWidget);
      expect(isEnabled(tester, 'payment_retry'), isTrue);
      expect(find.byKey(const Key('payment_opened')), findsNothing);
    });

    testWidgets('a 409 from the payment of a reservation that is still '
        'pending paints the message of the API and offers nothing to '
        'open', (tester) async {
      when(reservations.createPayment(any)).thenAnswer(
        (_) async =>
            rejected('La reserva ya no admite pagos.', statusCode: 409),
      );
      reservationAskedForIs(listedReservation('pending'));

      await confirmReservation(tester);

      expect(find.text('La reserva ya no admite pagos.'), findsOneWidget);
      expect(find.byKey(const Key('payment_retry')), findsNothing);
      expect(find.byKey(const Key('payment_reopen')), findsNothing);
      verifyNever(urlOpener.open(any));
    });

    testWidgets('when asking for the payment fails the page says the '
        'reservation exists and until when it can be paid, and trying again '
        'asks only for the payment', (tester) async {
      when(reservations.createPayment(any)).thenAnswer(
        (_) async => rejected('No recibimos respuesta del servidor.'),
      );
      await confirmReservation(tester);

      expect(find.byKey(const Key('reservation_detail')), findsOneWidget);
      expect(find.byKey(const Key('payment_deadline')), findsOneWidget);
      expect(find.text('No recibimos respuesta del servidor.'), findsOneWidget);
      verifyNever(urlOpener.open(any));

      when(
        reservations.createPayment(any),
      ).thenAnswer((_) async => answered(checkoutJson()));
      await tap(tester, 'payment_retry');

      verify(urlOpener.open(checkoutUrl)).called(1);
      verify(reservations.createPayment(reservationId)).called(2);
      verify(reservations.createReservation(any, any)).called(1);
    });

    testWidgets('coming back to the application asks the API for the state '
        'of the reservation, which is not shown as confirmed until the API '
        'says so', (tester) async {
      await confirmReservation(tester);
      reservationAskedForIs(listedReservation('pending'));

      // The person leaves for the payment page and comes back.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('payment_confirming')), findsOneWidget);
      expect(find.byKey(const Key('payment_confirmed')), findsNothing);
      // While it is pending the way back to the payment page is there.
      expect(isEnabled(tester, 'payment_reopen'), isTrue);

      reservationAskedForIs(listedReservation('confirmed'));
      await tap(tester, 'payment_refresh');

      expect(find.byKey(const Key('payment_confirmed')), findsOneWidget);
      expect(find.byKey(const Key('payment_confirming')), findsNothing);
      expect(find.byKey(const Key('payment_reopen')), findsNothing);
    });
  });

  group('the reservations of the tourist', () {
    /// The id of the reservation the tests open.
    const id = 41;

    final pending = listedReservation('pending', id: id);

    /// Every request for the list, by what it asked for, in its order.
    late List<Map<Symbol, dynamic>> asked;

    setUp(() {
      asked = [];
      when(
        reservations.fetchMine(
          group: anyNamed('group'),
          status: anyNamed('status'),
          dateFrom: anyNamed('dateFrom'),
          dateTo: anyNamed('dateTo'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      ).thenAnswer((invocation) async {
        asked.add(invocation.namedArguments);
        return [pending];
      });
      reservationAskedForIs(pending);
    });

    testWidgets('paying a pending one from the list takes one tap, which '
        'asks for its payment and hands over the exact address of the '
        'payment page', (tester) async {
      await openAt(tester, AppRoutes.myReservations);

      await tap(tester, 'payment_request');

      verify(reservations.createPayment(id)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
      // The tap that pays is not the one that opens the reservation.
      expect(address(tester), AppRoutes.myReservations);
    });

    testWidgets('paying from the page of a reservation takes one tap, which '
        'hands over the exact address of the payment page', (tester) async {
      await openAt(tester, AppRoutes.reservation(id));

      expect(find.byKey(const Key('payment_deadline')), findsOneWidget);

      await tap(tester, 'payment_request');

      verify(reservations.createPayment(id)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(find.byKey(const Key('payment_opened')), findsOneWidget);
    });

    testWidgets('the page of a confirmed reservation shows the reference and '
        'the date of its payment', (tester) async {
      final payment = paymentJson();
      reservationAskedForIs(
        Reservation.fromJson(
          ownReservationJson('confirmed', payments: [payment]),
        ),
      );
      await openAt(tester, AppRoutes.reservation(id));

      Finder inPayments(String text) => find.descendant(
        of: find.byKey(const Key('reservation_payments')),
        matching: find.text(text),
      );
      expect(inPayments('R-41-1'), findsOneWidget);
      expect(
        inPayments(momentLabel(DateTime.utc(2026, 12, 26, 17, 20))),
        findsOneWidget,
      );
      expect(find.byKey(const Key('payment_refund_due')), findsNothing);
      // Nobody came back from paying: there is nothing to say of it.
      expect(find.byType(PaymentPanel), findsNothing);
    });

    testWidgets('the page of an expired reservation whose payment arrived '
        'says that it is to be given back', (tester) async {
      reservationAskedForIs(
        Reservation.fromJson(
          ownReservationJson(
            'expired',
            payments: [
              paymentJson({'refund_due': true}),
            ],
          ),
        ),
      );
      await openAt(tester, AppRoutes.reservation(id));

      expect(find.byKey(const Key('payment_refund_due')), findsOneWidget);
    });

    testWidgets('the page of a reservation shows placeholders until the API '
        'answers, and then the reservation', (tester) async {
      final answer = Completer<Reservation?>();
      await openAt(tester, AppRoutes.myReservations);
      when(reservations.fetchOneOfMine(any)).thenAnswer((_) => answer.future);

      await tap(tester, 'reservation_open_$id');

      expect(address(tester), AppRoutes.reservation(id));
      expect(find.byKey(const Key('reservation_loading')), findsOneWidget);
      expect(find.byKey(const Key('reservation_detail')), findsNothing);

      answer.complete(pending);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('reservation_loading')), findsNothing);
      expect(find.byKey(const Key('reservation_detail')), findsOneWidget);
    });

    testWidgets('when asking for a reservation fails its page says what the '
        'API said, and trying again brings it', (tester) async {
      when(
        reservations.fetchOneOfMine(any),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));
      await openAt(tester, AppRoutes.reservation(id));

      expect(find.byKey(const Key('reservation_error')), findsOneWidget);
      expect(find.text('Sin respuesta.'), findsOneWidget);

      reservationAskedForIs(pending);
      await tapOn(
        tester,
        find.descendant(
          of: find.byType(AppErrorState),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );

      expect(find.byKey(const Key('reservation_detail')), findsOneWidget);
      expect(find.byKey(const Key('reservation_error')), findsNothing);
    });

    testWidgets('a reservation the tourist does not have is told as not '
        'found, with the way to the list', (tester) async {
      reservationAskedForIs(null);
      await openAt(tester, AppRoutes.reservation(id));

      expect(find.byKey(const Key('reservation_not_found')), findsOneWidget);

      await tap(tester, 'reservation_open_list');

      expect(address(tester), AppRoutes.myReservations);
      expect(find.byKey(const Key('reservations_list')), findsOneWidget);
    });

    testWidgets('opened by its address, a reservation asks for the list only '
        'when the person goes back to it', (tester) async {
      await openAt(tester, AppRoutes.reservation(id));

      expect(asked, isEmpty);

      await tap(tester, 'reservation_back');

      expect(address(tester), AppRoutes.myReservations);
      expect(asked, hasLength(1));
      expect(find.byKey(const Key('reservations_list')), findsOneWidget);
    });

    testWidgets('going back from a reservation asks for the list again, with '
        'the group and the filters it had', (tester) async {
      await openAt(tester, AppRoutes.myReservations);
      await tapOn(tester, find.text(reservationGroupLabel('all')));
      final firstDay = DateTime(today.year, today.month, today.day);
      await tap(tester, 'reservations_date_from');
      await tapOn(tester, find.byKey(ValueKey<DateTime>(firstDay)));
      final filtered = asked.last;
      expect(filtered[#group], 'all');
      expect(filtered[#dateFrom], firstDay);
      final askedBefore = asked.length;

      await tap(tester, 'reservation_open_$id');
      // Opening the reservation asks for nothing of the list.
      expect(asked, hasLength(askedBefore));

      // It is paid there, so the list no longer says the same.
      when(
        reservations.fetchMine(
          group: 'all',
          dateFrom: firstDay,
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      ).thenAnswer((invocation) async {
        asked.add(invocation.namedArguments);
        return [listedReservation('confirmed', id: id)];
      });
      await tap(tester, 'reservation_back');

      expect(asked, hasLength(askedBefore + 1));
      expect(asked.last, filtered);
      expect(find.text(reservationStatusLabel('confirmed')), findsOneWidget);
      expect(find.byType(PaymentPanel), findsNothing);
    });
  });

  group('cancelling a reservation', () {
    /// The id of the reservation the tests open.
    const id = 77;

    final question = find.byKey(const Key('cancel_question'));

    /// Makes the API cancel the reservation, and have it from then on as
    /// [after].
    void cancellingLeaves(Map<String, dynamic> after) {
      when(reservations.cancelReservation(any, any)).thenAnswer((_) async {
        reservationAskedForIs(Reservation.fromJson(after));
        return answered({'id': id, 'status': 'cancelled'});
      });
    }

    testWidgets('that is paid shows what is given back before the yes and '
        'sends that same amount; then it says what is owed', (tester) async {
      reservationAskedForIs(
        Reservation.fromJson(cancellableJson('confirmed', '68000.00')),
      );
      cancellingLeaves(cancelledJson(refundAmount: '68000.00'));
      await openAt(tester, AppRoutes.reservation(id));

      await tap(tester, 'reservation_cancel');

      expect(question, findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cancel_refund'))).data,
        formatCop(68000),
      );
      verifyNever(reservations.cancelReservation(any, any));

      await tap(tester, 'cancel_confirm');

      verify(reservations.cancelReservation(id, '68000.00')).called(1);
      expect(find.byKey(const Key('refund_pending')), findsOneWidget);
      expect(find.byKey(const Key('reservation_cancel')), findsNothing);
      expect(find.text(reservationStatusLabel('cancelled')), findsOneWidget);
    });

    testWidgets('keeping it sends nothing; cancelling an unpaid one takes the '
        'way to pay it away and says that it was cancelled', (tester) async {
      reservationAskedForIs(
        Reservation.fromJson(cancellableJson('pending', '0.00')),
      );
      cancellingLeaves(cancelledJson());
      await openAt(tester, AppRoutes.reservation(id));
      expect(find.byType(PaymentPanel), findsOneWidget);

      await tap(tester, 'reservation_cancel');
      // Nothing was paid: there is no amount to read.
      expect(find.byKey(const Key('cancel_refund')), findsNothing);
      await tap(tester, 'cancel_keep');

      expect(question, findsNothing);
      verifyNever(reservations.cancelReservation(any, any));
      expect(find.byType(PaymentPanel), findsOneWidget);

      await tap(tester, 'reservation_cancel');
      await tap(tester, 'cancel_confirm');

      verify(reservations.cancelReservation(id, '0.00')).called(1);
      expect(find.byKey(const Key('reservation_cancelled')), findsOneWidget);
      expect(find.byType(PaymentPanel), findsNothing);
    });
  });

  group('coming back from the payment page', () {
    /// The id of the reservation that was paid, and the transaction the
    /// payment page writes in its address.
    const id = 77;
    const transaction = '1234-1610641025-49201';

    /// The address the payment page comes back to with [transactionId].
    String backWith(String transactionId) =>
        '${AppRoutes.reservation(id)}?id=$transactionId&env=test';

    final confirming = find.byKey(const Key('payment_confirming'));
    final notApproved = find.byKey(const Key('payment_not_approved'));
    final attemptNotApproved = find.byKey(
      const Key('payment_attempt_not_approved'),
    );
    final confirmed = find.byKey(const Key('payment_confirmed'));

    testWidgets('with a payment that was not approved says so; paying again '
        'takes the transaction out of the address, in the same entry of the '
        'history, and the notice goes with it', (tester) async {
      reservationAskedForIs(
        listedReservation('pending', unapproved: [transaction]),
      );
      await openAt(tester, backWith(transaction));

      expect(notApproved, findsOneWidget);
      expect(confirming, findsNothing);

      final reported = addressesToldToTheBrowser(tester);
      await tap(tester, 'payment_request');

      verify(reservations.createPayment(id)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(address(tester), AppRoutes.reservation(id));
      expect(reported, [(AppRoutes.reservation(id), true)]);
      expect(notApproved, findsNothing);
      expect(find.byKey(const Key('payment_opened')), findsOneWidget);
    });

    testWidgets('with a transaction the API does not know asks for it three '
        'times by itself, and no more', (tester) async {
      reservationAskedForIs(
        listedReservation('pending', unapproved: ['1234-1-1']),
      );
      await openAt(tester, backWith(transaction));

      expect(confirming, findsOneWidget);
      expect(notApproved, findsNothing);
      verify(reservations.fetchOneOfMine(id)).called(1);

      for (final seconds in [3, 5, 8]) {
        await tester.pump(Duration(seconds: seconds - 1));
        verifyNever(reservations.fetchOneOfMine(id));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        verify(reservations.fetchOneOfMine(id)).called(1);
      }

      await tester.pump(const Duration(minutes: 5));
      verifyNever(reservations.fetchOneOfMine(id));
      // From then on the person asks.
      expect(confirming, findsOneWidget);
      expect(isEnabled(tester, 'payment_refresh'), isTrue);
    });

    testWidgets('asks for nothing more once the page is closed', (
      tester,
    ) async {
      reservationAskedForIs(listedReservation('pending'));
      when(
        reservations.fetchMine(
          group: anyNamed('group'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      ).thenAnswer((_) async => []);
      await openAt(tester, backWith(transaction));
      verify(reservations.fetchOneOfMine(id)).called(1);

      await tap(tester, 'reservation_back');
      await tester.pump(const Duration(minutes: 1));

      verifyNever(reservations.fetchOneOfMine(any));
    });

    testWidgets('shows the reservation as confirmed as soon as the API says '
        'so, without anyone tapping', (tester) async {
      reservationAskedForIs(listedReservation('pending'));
      await openAt(tester, backWith(transaction));
      expect(confirming, findsOneWidget);

      reservationAskedForIs(listedReservation('confirmed'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(confirmed, findsOneWidget);
      expect(confirming, findsNothing);
      expect(find.byKey(const Key('payment_reopen')), findsNothing);
    });

    testWidgets('without a transaction tells of an attempt that was not '
        'approved, offers to pay and to ask again, and asks for nothing by '
        'itself', (tester) async {
      reservationAskedForIs(
        listedReservation('pending', unapproved: [transaction]),
      );
      await openAt(tester, AppRoutes.reservation(id));
      await tester.pump(const Duration(minutes: 1));

      expect(attemptNotApproved, findsOneWidget);
      expect(isEnabled(tester, 'payment_request'), isTrue);
      expect(isEnabled(tester, 'payment_refresh'), isTrue);
      expect(notApproved, findsNothing);
      expect(confirming, findsNothing);
      verify(reservations.fetchOneOfMine(id)).called(1);
    });

    testWidgets('to the application with a new attempt that was not approved '
        'puts its notice in place of the wait', (tester) async {
      /// The person leaves the application and comes back to it.
      Future<void> leaveAndComeBack() async {
        tester.binding
          ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
          ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
      }

      reservationAskedForIs(listedReservation('pending'));
      await openAt(tester, AppRoutes.reservation(id));
      await tap(tester, 'payment_request');
      await leaveAndComeBack();
      expect(confirming, findsOneWidget);
      expect(attemptNotApproved, findsNothing);

      reservationAskedForIs(
        listedReservation('pending', unapproved: [transaction]),
      );
      await leaveAndComeBack();

      expect(attemptNotApproved, findsOneWidget);
      expect(confirming, findsNothing);
      expect(isEnabled(tester, 'payment_request'), isTrue);
    });

    testWidgets('with another transaction while the page is open starts it '
        'over', (tester) async {
      reservationAskedForIs(
        listedReservation('pending', unapproved: [transaction]),
      );
      await openAt(tester, backWith(transaction));
      expect(notApproved, findsOneWidget);

      GoRouter.of(
        tester.element(find.byType(ReservationDetailScreen)),
      ).go(backWith('1234-2-2'));
      await tester.pumpAndSettle();

      expect(confirming, findsOneWidget);
      expect(notApproved, findsNothing);
      verify(reservations.fetchOneOfMine(id)).called(2);
    });

    testWidgets('on a phone the payment goes over the reservation, and stays '
        'there when it is paid again', (tester) async {
      reservationAskedForIs(
        listedReservation('pending', unapproved: [transaction]),
      );
      await openAt(tester, backWith(transaction), window: const Size(375, 812));

      /// Whether the payment is painted over what was booked.
      bool isPaymentFirst() =>
          tester.getTopLeft(find.byType(PaymentPanel)).dy <
          tester.getTopLeft(find.byKey(const Key('reservation_data'))).dy;
      expect(isPaymentFirst(), isTrue);

      await tap(tester, 'payment_request');

      expect(find.byKey(const Key('payment_opened')), findsOneWidget);
      expect(isPaymentFirst(), isTrue);
    });
  });
}
