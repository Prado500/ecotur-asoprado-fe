import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/main.dart';
import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/screens/audit_log_screen.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/theme/app_text_style.dart';
import 'package:ecotur_app/view_models/admin_reservations_viewmodel.dart';
import 'package:ecotur_app/widgets/common/app_button.dart';
import 'package:ecotur_app/widgets/common/app_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'admin_reservation_detail_viewmodel_test.dart'
    show owedJson, receipt, recordedJson, refundAuditJson, refundedJson;
import 'admin_reservations_viewmodel_test.dart' show adminRows, choice;
import 'checkout_viewmodel_test.dart' show answered, rejected;
import 'models_test.dart'
    show adminDetailJson, adminPaymentJson, adminReservationJson, auditJson;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

// The whole application is mounted, with its theme, its real route table and
// its real fonts: whether the bar fits depends on how wide its words are. The
// services are doubled; the session is a real one of its own.

void main() {
  const desktop = Size(1280, 800);

  late MockCatalogService catalog;
  late MockUserService users;
  late MockReservationService reservations;
  late MockUrlOpenerService urlOpener;

  /// The queries the list of reservations was asked for with, in order.
  late List<Map<String, String>> asked;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const fonts = {
      AppTextStyles.bodyFamily: [
        'dm_sans/DMSans_18pt-Regular.ttf',
        'dm_sans/DMSans_18pt-Medium.ttf',
        'dm_sans/DMSans_18pt-Bold.ttf',
      ],
      AppTextStyles.headingFamily: [
        'bricolage_grotesque/BricolageGrotesque_24pt-Bold.ttf',
        'bricolage_grotesque/BricolageGrotesque_24pt-ExtraBold.ttf',
      ],
    };
    for (final MapEntry(key: family, value: files) in fonts.entries) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load('assets/fonts/$file'));
      }
      await loader.load();
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    catalog = MockCatalogService();
    users = MockUserService();
    reservations = MockReservationService();
    urlOpener = MockUrlOpenerService();

    when(catalog.fetchServices()).thenAnswer((_) async => []);
    when(
      users.fetchMyProfile(),
    ).thenAnswer((_) async => answered({'first_name': 'Marta'}));
    when(users.fetchUsers()).thenAnswer((_) async => []);
    when(users.fetchDeletedUsers()).thenAnswer((_) async => []);

    asked = [];
    when(
      reservations.fetchAll(
        filters: anyNamed('filters'),
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
      ),
    ).thenAnswer((invocation) async {
      final filters = invocation.namedArguments[#filters] as ReservationFilters;
      asked.add(filters.toQueryParameters());
      return adminRows(1, firstId: 41);
    });
    when(reservations.fetchPackageChoices()).thenAnswer((_) async => [choice]);
  });

  /// Makes the API describe the reservation 41 as [json] from now on.
  void apiHas(Map<String, dynamic> json) {
    when(
      reservations.fetchOne(41),
    ).thenAnswer((_) async => AdminReservationDetail.fromJson(json));
  }

  /// Mounts the application at [address], signed in with [role], on a
  /// [window] that is a desktop unless a test says otherwise, with the text
  /// of the system [textScale] times as large.
  Future<void> openAt(
    WidgetTester tester,
    String address, {
    String role = 'admin',
    Size window = desktop,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final platform = tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..defaultRouteNameTestValue = address;
    addTearDown(platform.clearTextScaleFactorTestValue);
    addTearDown(platform.clearDefaultRouteNameTestValue);

    // A test that opens the application twice starts it over.
    await tester.pumpWidget(const SizedBox.shrink());

    final session = SessionService();
    await session.establishSession(tokenWith({'role': role}));

    await tester.pumpWidget(
      EcoturApp(
        services: AppServices(
          session: session,
          catalogService: catalog,
          userService: users,
          reservationService: reservations,
          urlOpenerService: urlOpener,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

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

  /// The address the router is at.
  String address(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(Navigator).first),
  ).state.uri.toString();

  /// The way to [section] in the bar, or in its menu once it is open.
  Finder placeOf(AdminSection section) =>
      find.byKey(ValueKey<String>('admin_place_${section.name}'));

  final menu = find.byKey(const Key('admin_menu'));

  group('the bar of the administration', () {
    // An overflow fails the test by itself.
    for (final (width, textScale, isWrittenOut) in [
      (320.0, 1.0, false),
      (375.0, 1.0, false),
      (899.0, 1.0, false),
      (900.0, 1.0, true),
      (1280.0, 1.0, true),
      (320.0, 2.0, false),
      (375.0, 2.0, false),
      (899.0, 2.0, false),
      (900.0, 2.0, false),
      (1280.0, 2.0, true),
    ]) {
      testWidgets('at $width px with the text at $textScale it has the five '
          'places ${isWrittenOut ? 'written out' : 'in a menu'}, whole', (
        tester,
      ) async {
        await openAt(
          tester,
          AppRoutes.admin,
          window: Size(width, 800),
          textScale: textScale,
        );

        expect(menu, isWrittenOut ? findsNothing : findsOneWidget);
        if (!isWrittenOut) await tapOn(tester, menu);

        for (final section in AdminSection.values) {
          final label = find.descendant(
            of: placeOf(section),
            matching: find.text(section.label),
          );
          expect(label, findsOneWidget, reason: section.name);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: label, matching: find.byType(RichText)),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: section.name);
        }
      });
    }

    testWidgets('tells a screen reader which place the page belongs to, '
        'written out and in the menu', (tester) async {
      final semantics = tester.ensureSemantics();

      for (final window in [desktop, const Size(375, 800)]) {
        await openAt(tester, AppRoutes.admin, window: window);
        if (menu.evaluate().isNotEmpty) await tapOn(tester, menu);

        for (final section in AdminSection.values) {
          expect(
            tester.getSemantics(placeOf(section)),
            containsSemantics(isSelected: section == AdminSection.panel),
            reason: '${section.name} at ${window.width} px',
          );
        }
      }
      semantics.dispose();
    });

    testWidgets('leads to a place written out and from the menu', (
      tester,
    ) async {
      await openAt(tester, AppRoutes.admin);
      await tapOn(tester, placeOf(AdminSection.users));
      expect(address(tester), AppRoutes.adminUsers);

      await openAt(tester, AppRoutes.admin, window: const Size(375, 800));
      await tapOn(tester, menu);
      await tapOn(tester, placeOf(AdminSection.audit));
      expect(address(tester), AppRoutes.adminAudit);
      expect(find.byType(AuditLogScreen), findsOneWidget);
    });

    testWidgets('is the one of the public pages, without the five places, on '
        'the cover', (tester) async {
      await openAt(tester, AppRoutes.admin);
      // The logo leads there. The application opened without an address takes
      // an administrator to their home instead.
      await tapOn(tester, find.byTooltip('Inicio'));

      expect(address(tester), AppRoutes.home);
      expect(find.byType(AppTopBar), findsOneWidget);
      expect(menu, findsNothing);
      for (final section in AdminSection.values) {
        expect(placeOf(section), findsNothing, reason: section.name);
      }
    });
  });

  group('the home of the administration', () {
    final greeting = find.byKey(const Key('dashboard_greeting'));

    testWidgets('greets by the name', (tester) async {
      await openAt(tester, AppRoutes.admin);

      expect(tester.widget<Text>(greeting).data, 'Hola, Marta');
    });

    testWidgets('greets without a name, and tells of no failure, when the '
        'profile does not arrive', (tester) async {
      when(
        users.fetchMyProfile(),
      ).thenAnswer((_) async => rejected('No pudimos cargar tu perfil.'));

      await openAt(tester, AppRoutes.admin);

      expect(tester.widget<Text>(greeting).data, 'Hola');
      expect(find.text('No pudimos cargar tu perfil.'), findsNothing);
      expect(find.byKey(const Key('dashboard_users')), findsOneWidget);
    });

    testWidgets('leads to the reservations, to the users and to the audit '
        'log', (tester) async {
      for (final (card, destination) in [
        ('dashboard_reservations', AppRoutes.adminReservations),
        ('dashboard_users', AppRoutes.adminUsers),
        ('dashboard_audit', AppRoutes.adminAudit),
      ]) {
        await openAt(tester, AppRoutes.admin);
        await tap(tester, card);
        expect(address(tester), destination);
      }
    });
  });

  /// Every width and text size the pages of the reservations are mounted at.
  /// An overflow fails the test by itself.
  final sizes = [
    for (final textScale in [1.0, 2.0])
      for (final width in [320.0, 375.0, 899.0, 900.0, 1280.0])
        (width, textScale),
  ];

  group('the reservations of the administration', () {
    /// The row of the reservation 41.
    final row = find.byKey(const Key('admin_reservation_41'));

    /// Chooses [value] in the selector with [key].
    Future<void> choose<T>(WidgetTester tester, String key, T value) async {
      await tap(tester, key);
      final item = find
          .byWidgetPredicate(
            (widget) => widget is DropdownMenuItem<T> && widget.value == value,
          )
          .last;
      await tester.tap(find.descendant(of: item, matching: find.byType(Text)));
      await tester.pumpAndSettle();
    }

    testWidgets('fit at every width and text size, also with long names, a '
        'refund and an account in the bin', (tester) async {
      final long = Reservation.fromJson(
        adminReservationJson(
          touristDeletedAt: '2027-01-01T08:15:00Z',
          changes: {
            'first_name': 'Maximiliano Bartolomé',
            'last_name': 'Montealegre-Santacruz Villavicencio',
            'email': 'maximiliano.montealegre.santacruz@un-correo-largo.com.co',
            'service_name': 'Cabalgata Por La Ribera Del Embalse De Prado',
            'total_amount': '12180000.00',
            'refund_amount': '9744000.00',
          },
        ),
      );
      when(
        reservations.fetchAll(
          filters: anyNamed('filters'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      ).thenAnswer((_) async => [long, ...adminRows(19, firstId: 100)]);

      for (final (width, textScale) in sizes) {
        await openAt(
          tester,
          AppRoutes.adminReservations,
          window: Size(width, 800),
          textScale: textScale,
        );

        expect(row, findsOneWidget, reason: '$width px at $textScale');
        expect(find.byKey(const Key('admin_reservations_more')), findsOne);
      }
    });

    testWidgets('are searched and filtered, and one of them opens and closes '
        'with the search and the filters as they were', (tester) async {
      apiHas(adminDetailJson());
      await openAt(tester, AppRoutes.adminReservations);

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('admin_reservations_search')),
          matching: find.byType(EditableText),
        ),
        'ana',
      );
      await tester.pump(AdminReservationsViewModel.searchPause);
      await tester.pumpAndSettle();
      await choose<String?>(tester, 'admin_reservations_status', 'live');
      await choose<int?>(tester, 'admin_reservations_package', choice.id);
      final filtered = asked.last;
      expect(filtered, {
        'search': 'ana',
        'status': 'live',
        'service_id': '${choice.id}',
        'sort': 'newest',
      });
      final askedBefore = asked.length;

      await tapOn(tester, row);
      expect(address(tester), AppRoutes.adminReservation(41));
      expect(find.byKey(const Key('admin_reservation_detail')), findsOneWidget);
      // Opening it asks for nothing of the list.
      expect(asked, hasLength(askedBefore));

      await tap(tester, 'admin_reservation_back');

      expect(address(tester), AppRoutes.adminReservations);
      expect(asked, hasLength(askedBefore + 1));
      expect(asked.last, filtered);
      expect(find.text('ana'), findsOneWidget);

      await tap(tester, 'admin_reservations_clear_filters');

      expect(asked.last, {'sort': 'newest'});
      expect(find.text('ana'), findsNothing);
      expect(
        find.byKey(const Key('admin_reservations_clear_filters')),
        findsNothing,
      );
    });

    testWidgets('leave the filter by package out when the packages do not '
        'arrive', (tester) async {
      when(
        reservations.fetchPackageChoices(),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));

      await openAt(tester, AppRoutes.adminReservations);

      expect(find.byKey(const Key('admin_reservations_package')), findsNothing);
      expect(find.byKey(const Key('admin_reservations_status')), findsOne);
      expect(row, findsOneWidget);
    });

    testWidgets('say why when they do not arrive, with a way to try '
        'again', (tester) async {
      when(
        reservations.fetchAll(
          filters: anyNamed('filters'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));
      await openAt(tester, AppRoutes.adminReservations);
      expect(find.text('Sin respuesta.'), findsOneWidget);

      when(
        reservations.fetchAll(
          filters: anyNamed('filters'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      ).thenAnswer((_) async => []);
      await tapOn(
        tester,
        find.descendant(
          of: find.byKey(const Key('admin_reservations_error')),
          matching: find.byType(AppButton),
        ),
      );

      expect(find.byKey(const Key('admin_reservations_empty')), findsOneWidget);
    });
  });

  group('a reservation of the administration', () {
    final pending = find.byKey(const Key('refund_pending'));
    final done = find.byKey(const Key('refund_done'));

    /// Types [text] as the receipt and taps the button that records.
    Future<void> sendReceipt(WidgetTester tester, String text) async {
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('refund_receipt')),
          matching: find.byType(EditableText),
        ),
        text,
      );
      // The page may still be moving to bring the field into view.
      await tester.pumpAndSettle();
      await tap(tester, 'refund_record');
    }

    testWidgets('fits at every width and text size, with a refund to record, '
        'its payments and its history', (tester) async {
      apiHas(
        owedJson(
          payments: [
            adminPaymentJson({'id': 1, 'status': 'declined'}),
            adminPaymentJson({'id': 2, 'refund_due': true}),
          ],
          auditTrail: [
            auditJson('Reservation', 'UPDATE', {
              'status': {'old': 'pending', 'new': 'confirmed'},
            }),
          ],
        ),
      );

      for (final (width, textScale) in sizes) {
        await openAt(
          tester,
          AppRoutes.adminReservation(41),
          window: Size(width, 800),
          textScale: textScale,
        );

        expect(pending, findsOneWidget, reason: '$width px at $textScale');
        expect(
          find.byKey(const Key('admin_payment_refund_due')),
          findsOneWidget,
        );
      }
    });

    testWidgets('records its refund from the receipt to the notice that it '
        'is done', (tester) async {
      apiHas(owedJson());
      when(reservations.recordRefund(any, any)).thenAnswer((_) async {
        apiHas(refundedJson(auditTrail: [refundAuditJson()]));
        return answered(recordedJson());
      });
      await openAt(tester, AppRoutes.adminReservation(41));

      await sendReceipt(tester, receipt);

      // The question has the amount, the tourist and the receipt in view, and
      // nothing is sent before the yes.
      final question = tester
          .widget<Text>(find.byKey(const Key('refund_question_data')))
          .data!;
      for (final part in [r'$68.000', 'Ana Ruiz', receipt]) {
        expect(question, contains(part));
      }
      verifyNever(reservations.recordRefund(any, any));

      await tap(tester, 'refund_confirm');

      verify(reservations.recordRefund(41, receipt)).called(1);
      expect(done, findsOneWidget);
      expect(pending, findsNothing);
      expect(
        find.descendant(of: done, matching: find.textContaining(receipt)),
        findsOneWidget,
      );
    });

    testWidgets('sends nothing when the person goes back from the question, '
        'and keeps what was typed', (tester) async {
      apiHas(owedJson());
      await openAt(tester, AppRoutes.adminReservation(41));

      await sendReceipt(tester, receipt);
      await tap(tester, 'refund_back');

      expect(find.byKey(const Key('refund_question')), findsNothing);
      expect(find.text(receipt), findsOneWidget);
      verifyNever(reservations.recordRefund(any, any));
    });

    testWidgets('asks nothing with a blank receipt', (tester) async {
      apiHas(owedJson());
      await openAt(tester, AppRoutes.adminReservation(41));

      await sendReceipt(tester, '   ');

      expect(find.byKey(const Key('refund_question')), findsNothing);
      expect(find.text('Escribe el comprobante.'), findsOneWidget);
      verifyNever(reservations.recordRefund(any, any));
    });

    testWidgets('keeps the receipt that was typed when the API gives no '
        'answer and when the window changes its layout', (tester) async {
      apiHas(owedJson());
      when(
        reservations.recordRefund(any, any),
      ).thenAnswer((_) async => rejected('Sin respuesta.'));
      await openAt(tester, AppRoutes.adminReservation(41));

      await sendReceipt(tester, receipt);
      await tap(tester, 'refund_confirm');

      expect(find.text('Sin respuesta.'), findsOneWidget);
      expect(find.text(receipt), findsOneWidget);

      tester.view.physicalSize = const Size(375, 800);
      await tester.pumpAndSettle();

      expect(find.text(receipt), findsOneWidget);
    });

    testWidgets('unfolds its whole history without asking again', (
      tester,
    ) async {
      apiHas(
        adminDetailJson(
          auditTrail: [
            auditJson('Reservation', 'CREATE', {'status': 'pending'}),
            for (var i = 0; i < 3; i++)
              auditJson('PaymentAttempt', 'CREATE', {'status': 'pending'}),
          ],
        ),
      );
      await openAt(tester, AppRoutes.adminReservation(41));
      // The oldest one is the fourth.
      expect(find.text('Reserva creada'), findsNothing);

      await tap(tester, 'admin_reservation_whole_history');

      expect(find.text('Reserva creada'), findsOneWidget);
      verify(reservations.fetchOne(41)).called(1);
    });

    testWidgets('that does not exist leads to the list', (tester) async {
      when(reservations.fetchOne(any)).thenAnswer((_) async => null);
      await openAt(tester, AppRoutes.adminReservation(41));
      expect(
        find.byKey(const Key('admin_reservation_not_found')),
        findsOneWidget,
      );

      await tap(tester, 'admin_reservation_open_list');

      expect(address(tester), AppRoutes.adminReservations);
      expect(asked, hasLength(1));
    });
  });
}
