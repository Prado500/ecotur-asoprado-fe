import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/main.dart';
import 'package:ecotur_app/screens/audit_log_screen.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/theme/app_text_style.dart';
import 'package:ecotur_app/widgets/common/app_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'checkout_viewmodel_test.dart' show answered, rejected;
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
  });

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

    testWidgets('leads to the users and to the audit log', (tester) async {
      for (final (card, destination) in [
        ('dashboard_users', AppRoutes.adminUsers),
        ('dashboard_audit', AppRoutes.adminAudit),
      ]) {
        await openAt(tester, AppRoutes.admin);
        await tap(tester, card);
        expect(address(tester), destination);
      }
    });
  });
}
