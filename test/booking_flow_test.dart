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
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_viewmodel_test.dart' show packageWith;
import 'checkout_viewmodel_test.dart'
    show answered, checkoutJson, checkoutUrl, rejected, reservationJson;
import 'payment_viewmodel_test.dart' show listedReservation;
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

  /// Makes the API list [status] as the state of the reservation among the
  /// upcoming ones of the tourist.
  void reservationIs(String status) {
    when(
      reservations.fetchMine(
        group: anyNamed('group'),
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
      ),
    ).thenAnswer(
      (invocation) async => invocation.namedArguments[#group] == 'upcoming'
          ? [listedReservation(status)]
          : [],
    );
  }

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

    testWidgets('with the reservation created the payment is asked for '
        'once, without another tap, and nothing is opened', (tester) async {
      await openCheckout(tester);

      await tap(tester, 'checkout_confirm');

      verify(reservations.createPayment(reservationId)).called(1);
      verify(reservations.createReservation(packageId, day)).called(1);
      verifyNever(urlOpener.open(any));
      expect(
        find.byKey(const Key('checkout_reservation_created')),
        findsOneWidget,
      );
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
        greaterThanOrEqualTo(tester.getRect(find.byType(BookingDates)).bottom),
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

    testWidgets('the page shows the total, the deadline and a single '
        'button; its tap hands over the exact address of the payment page '
        'and leaves the payment being confirmed', (tester) async {
      await confirmReservation(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('checkout_summary')),
          matching: find.text(formatCop(85000)),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('payment_deadline')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PaymentPanel),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
        findsOneWidget,
      );

      await tap(tester, 'payment_open');

      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(find.byKey(const Key('payment_confirming')), findsOneWidget);
    });

    testWidgets('when the payment page does not open the page says so and '
        'the button stays', (tester) async {
      when(urlOpener.open(any)).thenAnswer((_) async => false);
      await confirmReservation(tester);

      await tap(tester, 'payment_open');

      expect(find.byKey(const Key('payment_open_failed')), findsOneWidget);
      expect(isEnabled(tester, 'payment_open'), isTrue);
      expect(find.byKey(const Key('payment_confirming')), findsNothing);
    });

    testWidgets('a 409 from the payment paints the message of the API and '
        'offers nothing to open', (tester) async {
      when(reservations.createPayment(any)).thenAnswer(
        (_) async =>
            rejected('La reserva ya no admite pagos.', statusCode: 409),
      );

      await confirmReservation(tester);

      expect(find.text('La reserva ya no admite pagos.'), findsOneWidget);
      expect(find.byKey(const Key('payment_open')), findsNothing);
      expect(find.byKey(const Key('payment_retry')), findsNothing);
    });

    testWidgets('when asking for the payment fails the page says the '
        'reservation exists, and trying again asks only for the '
        'payment', (tester) async {
      when(reservations.createPayment(any)).thenAnswer(
        (_) async => rejected('No recibimos respuesta del servidor.'),
      );
      await confirmReservation(tester);

      expect(
        find.byKey(const Key('checkout_reservation_created')),
        findsOneWidget,
      );
      expect(find.text('No recibimos respuesta del servidor.'), findsOneWidget);
      expect(find.byKey(const Key('payment_open')), findsNothing);

      when(
        reservations.createPayment(any),
      ).thenAnswer((_) async => answered(checkoutJson()));
      await tap(tester, 'payment_retry');

      expect(find.byKey(const Key('payment_open')), findsOneWidget);
      verify(reservations.createPayment(reservationId)).called(2);
      verify(reservations.createReservation(any, any)).called(1);
    });

    testWidgets('the reservation is not shown as confirmed until the API '
        'lists it so', (tester) async {
      final confirmed = find.text(reservationStatusLabel('confirmed'));
      await confirmReservation(tester);
      await tap(tester, 'payment_open');

      // Having opened the payment page confirms nothing.
      expect(confirmed, findsNothing);
      expect(find.byKey(const Key('payment_confirmed')), findsNothing);

      reservationIs('pending');
      await tap(tester, 'payment_refresh');

      expect(confirmed, findsNothing);
      expect(find.byKey(const Key('payment_confirming')), findsOneWidget);
      // While it is pending the way back to the payment page is there.
      expect(isEnabled(tester, 'payment_reopen'), isTrue);

      reservationIs('confirmed');
      await tap(tester, 'payment_refresh');

      expect(find.byKey(const Key('payment_confirmed')), findsOneWidget);
      expect(confirmed, findsWidgets);
      expect(find.byKey(const Key('payment_confirming')), findsNothing);
      expect(find.byKey(const Key('payment_reopen')), findsNothing);
    });

    testWidgets('coming back to the application asks the API for the state '
        'of the reservation', (tester) async {
      reservationIs('confirmed');
      await confirmReservation(tester);
      await tap(tester, 'payment_open');
      expect(find.byKey(const Key('payment_confirmed')), findsNothing);

      // The person leaves for the payment page and comes back.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('payment_confirmed')), findsOneWidget);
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

    testWidgets('paying a pending one from the list asks for its payment '
        'once, and the button that follows hands over the exact address of '
        'the payment page', (tester) async {
      await openAt(tester, AppRoutes.myReservations);

      await tap(tester, 'payment_request');

      verify(reservations.createPayment(id)).called(1);
      verifyNever(urlOpener.open(any));
      // The tap that pays is not the one that opens the reservation.
      expect(address(tester), AppRoutes.myReservations);

      await tap(tester, 'payment_open');

      verify(urlOpener.open(checkoutUrl)).called(1);
      verifyNever(reservations.createPayment(any));
    });

    testWidgets('paying from the page of a reservation hands over the exact '
        'address of the payment page', (tester) async {
      await openAt(tester, AppRoutes.reservation(id));

      expect(find.byKey(const Key('payment_deadline')), findsOneWidget);

      await tap(tester, 'payment_request');
      await tap(tester, 'payment_open');

      verify(reservations.createPayment(id)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(find.byKey(const Key('payment_confirming')), findsOneWidget);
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
}
