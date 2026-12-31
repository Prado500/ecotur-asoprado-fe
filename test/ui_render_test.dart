import 'package:ecotur_app/models/tourist_service_model.dart';
import 'package:ecotur_app/screens/verification_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import application screens
import 'package:ecotur_app/screens/auth_screen.dart';
import 'package:ecotur_app/screens/catalog_screen.dart';
import 'package:ecotur_app/screens/admin_dashboard_screen.dart';
import 'package:ecotur_app/screens/admin_kanban_screen.dart';
import 'package:ecotur_app/screens/admin_create_package_screen.dart';
import 'package:ecotur_app/screens/admin_user_form_screen.dart'; // <-- Nuevo import

// Import domain and state management services
import 'package:ecotur_app/services/catalog_service.dart';
import 'package:ecotur_app/services/auth_service.dart';
import 'package:ecotur_app/services/reservation_service.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/services/url_opener_service.dart';
import 'package:ecotur_app/services/user_service.dart'; // <-- Import corregido

// Import the theme the application mounts
import 'package:ecotur_app/theme/app_theme.dart';

// Import the widgets the screens are expected to paint
import 'package:ecotur_app/widgets/common/app_empty_state.dart';
import 'package:ecotur_app/widgets/common/app_logo.dart';
import 'package:ecotur_app/widgets/common/app_shell.dart';

import 'ui_render_test.mocks.dart';

// Inject UserService into the Mock generator
@GenerateMocks([
  CatalogService,
  AuthService,
  SessionService,
  UserService,
  ReservationService,
  UrlOpenerService,
])
void main() {
  setUpAll(() {
    dotenv.loadFromString(
      envString: '''
API_URL=http://localhost:8000
    ''',
    );
  });

  group('UI Rendering Quality Gate', () {
    // --- TEST 1: LOGIN SCREEN ---
    testWidgets(
      'Should render the Login screen with its critical input fields',
      (WidgetTester tester) async {
        final mockAuthService = MockAuthService();
        final mockSessionService = MockSessionService();

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: AuthScreen(
              authService: mockAuthService,
              sessionService: mockSessionService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('auth_tab_login')), findsOneWidget);
        expect(find.byKey(const Key('login_email')), findsOneWidget);
        expect(find.byKey(const Key('login_password')), findsOneWidget);
        expect(find.byKey(const Key('login_submit')), findsOneWidget);
        // It is a dialog of its own: the cross that closes it is in view,
        // and it paints no logo: the bar behind it already shows one.
        expect(find.byKey(const Key('login_close')), findsOneWidget);
        expect(find.byType(AppLogo), findsNothing);
        expect(find.byType(Image), findsNothing);
      },
    );

    // --- TEST 2: PUBLIC COVER WITH THE CATALOG (NO SESSION) ---
    testWidgets(
      'Should render the public cover inside the shared frame without a session',
      (WidgetTester tester) async {
        final mockCatalogService = MockCatalogService();
        // The real session over empty storage: nobody is signed in. A
        // generated double would never tell the frame that it changed.
        SharedPreferences.setMockInitialValues({});
        final session = SessionService();

        when(mockCatalogService.fetchServices()).thenAnswer((_) async => []);

        // The cover takes most of the height of the window. In one this
        // tall the message of the empty catalog, which comes after it, is
        // whole inside the window.
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: CatalogScreen(
              catalogService: mockCatalogService,
              sessionService: session,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('catalog_title')), findsOneWidget);
        expect(find.byType(AppShell), findsOneWidget);
        expect(find.byType(AppEmptyState), findsOneWidget);
        verify(mockCatalogService.fetchServices()).called(1);
      },
    );

    // --- TEST 3: VERIFICATION SCREEN ---
    testWidgets('Should render the Verification screen and its initial state', (
      WidgetTester tester,
    ) async {
      final mockAuthService = MockAuthService();
      // The page lives inside the shared frame, which listens to the
      // session: a real one over empty storage, as in the cover above.
      SharedPreferences.setMockInitialValues({});
      final session = SessionService();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: VerificationScreen(
            token: "dummy_jwt_token",
            authService: mockAuthService,
            sessionService: session,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('verification_title')), findsOneWidget);
      expect(find.byKey(const Key('verification_submit')), findsOneWidget);
      expect(find.byType(AppShell), findsOneWidget);
      // Nothing is sent, and no other link is offered, before the person
      // asks for it.
      expect(find.byKey(const Key('verification_resend')), findsNothing);
      verifyNever(mockAuthService.verifyEmail(any));
    });

    // --- TEST 4: ADMIN DASHBOARD HUB ---
    testWidgets('Should render Admin Action Hub and hydrate profile', (
      WidgetTester tester,
    ) async {
      final mockUserService = MockUserService(); // <-- Cambiado a UserService

      // Stubbing the profile hydration response
      when(mockUserService.fetchMyProfile()).thenAnswer(
        (_) async => {
          'success': true,
          'data': {'first_name': 'Admin'},
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: AdminDashboardScreen(userService: mockUserService),
        ),
      );
      await tester.pumpAndSettle();

      // Validate UI Structure
      expect(find.byKey(const Key('dashboard_packages')), findsOneWidget);
      expect(find.byKey(const Key('dashboard_users')), findsOneWidget);

      // Verify hydration logic executed
      verify(mockUserService.fetchMyProfile()).called(1);
    });

    // --- TEST 5: ADMIN KANBAN SCREEN (PACKAGES) ---
    testWidgets('Should render Admin Kanban Screen for Packages', (
      WidgetTester tester,
    ) async {
      final mockCatalogService = MockCatalogService();
      final mockUserService = MockUserService();

      // Stub concurrent API calls
      when(mockCatalogService.fetchServices()).thenAnswer((_) async => []);
      when(
        mockCatalogService.fetchInactiveServices(),
      ).thenAnswer((_) async => []);
      when(
        mockCatalogService.fetchDeletedServices(),
      ).thenAnswer((_) async => []);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: AdminKanbanScreen(
            entityType: 'paquetes',
            catalogService: mockCatalogService,
            userService: mockUserService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Validate Kanban Columns exist
      expect(find.byKey(const Key('kanban_column_auditar')), findsOneWidget);
      expect(find.byKey(const Key('kanban_column_eliminados')), findsOneWidget);
      expect(find.byKey(const Key('kanban_column_inactivos')), findsOneWidget);
      expect(find.byKey(const Key('kanban_column_activos')), findsOneWidget);
      // The way to the public catalog belongs to the packages board
      expect(find.byKey(const Key('kanban_public_catalog')), findsOneWidget);
    });

    // --- TEST 6: ADMIN KANBAN SCREEN (USERS) ---
    testWidgets('Should render Admin Kanban Screen for Users', (
      WidgetTester tester,
    ) async {
      final mockCatalogService = MockCatalogService();
      final mockUserService = MockUserService();

      // Stub concurrent API calls specifically for users
      when(mockUserService.fetchUsers()).thenAnswer((_) async => []);
      when(mockUserService.fetchDeletedUsers()).thenAnswer((_) async => []);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: AdminKanbanScreen(
            entityType: 'usuarios',
            catalogService: mockCatalogService,
            userService: mockUserService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Validate User Kanban Columns exist
      expect(find.byKey(const Key('kanban_column_auditar')), findsOneWidget);
      expect(find.byKey(const Key('kanban_column_eliminados')), findsOneWidget);
      expect(find.byKey(const Key('kanban_column_inactivos')), findsOneWidget);
      expect(find.byKey(const Key('kanban_column_activos')), findsOneWidget);
      // The users board has no public catalog to open
      expect(find.byKey(const Key('kanban_public_catalog')), findsNothing);
    });

    // --- TEST 7: ADMIN USER FORM SCREEN (BIMODAL) ---
    testWidgets(
      'Should render Admin User Form with Creation Constraints and RBAC Dropdown',
      (WidgetTester tester) async {
        final mockUserService = MockUserService();
        final mockSessionService = MockSessionService();

        // Simulate Superadmin hierarchical claims
        when(mockSessionService.userRole).thenReturn('superadmin');
        when(
          mockSessionService.checkExistingSession(),
        ).thenAnswer((_) async => true);

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: AdminUserFormScreen(
              userService: mockUserService,
              sessionService: mockSessionService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The fields that only a new account asks for
        expect(find.byKey(const Key('user_form_cedula')), findsOneWidget);
        expect(find.byKey(const Key('user_form_password')), findsOneWidget);

        // Asserts that the Superadmin exclusive role selector was successfully rendered
        expect(find.byKey(const Key('user_form_role')), findsOneWidget);

        expect(find.byKey(const Key('user_form_submit')), findsOneWidget);
      },
    );

    // --- TEST 8: ADMIN CREATE PACKAGE SCREEN (CREATION MODE) ---
    testWidgets(
      'Should render Admin Package Form in Creation Mode with upload button',
      (WidgetTester tester) async {
        final mockCatalogService = MockCatalogService();

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: AdminCreatePackageScreen(catalogService: mockCatalogService),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('package_form_upload')), findsOneWidget);
        expect(find.byKey(const Key('package_form_submit')), findsOneWidget);
        // A new package starts without images
        expect(find.byKey(const Key('package_image_label_0')), findsNothing);
      },
    );

    // --- TEST 9: ADMIN CREATE PACKAGE SCREEN (EDITION MODE) ---
    testWidgets(
      'Should render Admin Package Form in Edition Mode with Read-Only UI',
      (WidgetTester tester) async {
        final mockCatalogService = MockCatalogService();

        // Stubbing an existing service to trigger Edition Mode
        final dummyService = TouristService(
          id: 1,
          name: 'Paquete de Prueba en Nube',
          description: 'Descripción',
          category: 'recreacional',
          basePrice: 50000,
          partySize: 10,
          isAvailable: true,
          imageUrls: [
            'https://azure.com/img1.jpg',
            'https://azure.com/img2.jpg',
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: AdminCreatePackageScreen(
              catalogService: mockCatalogService,
              serviceToEdit: dummyService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The two images the package already has are listed
        expect(find.byKey(const Key('package_image_label_0')), findsOneWidget);
        expect(find.byKey(const Key('package_image_label_1')), findsOneWidget);
        expect(find.byKey(const Key('package_form_submit')), findsOneWidget);
        // The upload button is painted in edit mode too: images can be added
        expect(find.byKey(const Key('package_form_upload')), findsOneWidget);
      },
    );
  });
}
