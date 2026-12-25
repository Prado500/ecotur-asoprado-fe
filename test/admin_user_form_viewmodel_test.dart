import 'package:ecotur_app/models/user_model.dart';
import 'package:ecotur_app/view_models/admin_user_form_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'ui_render_test.mocks.dart';

void main() {
  late MockUserService userService;
  late MockSessionService sessionService;
  late AdminUserFormViewModel viewModel;

  setUp(() {
    userService = MockUserService();
    sessionService = MockSessionService();
  });

  tearDown(() => viewModel.dispose());

  /// Signs in someone with [role]; the stored session can be read.
  void signInAs(String role) {
    when(sessionService.userRole).thenReturn(role);
    when(sessionService.checkExistingSession()).thenAnswer((_) async => true);
  }

  /// Types a complete new account and picks [role] for it. With null the
  /// role selector is left as it starts.
  void fillForm({String? role = 'admin'}) {
    viewModel.cedulaController.text = ' 1005911792 ';
    viewModel.firstNameController.text = 'Ana María';
    viewModel.lastNameController.text = 'Pérez';
    viewModel.phoneController.text = '3120000000';
    viewModel.emailController.text = 'ana@correo.com';
    viewModel.passwordController.text = 'Temporal123';
    if (role != null) viewModel.setRole(role);
  }

  /// An account that already exists, as the users board hands it over.
  UserModel existingUser() => UserModel(
    id: 7,
    cedula: '100001',
    email: 'luis@correo.com',
    firstName: 'Luis',
    lastName: 'Rojas',
    phone: '3001234567',
    role: 'tourist',
    isActive: true,
    createdAt: DateTime(2026),
  );

  group('saveUser', () {
    test(
      'creates the account through the superadmin route with the chosen role',
      () async {
        signInAs('superadmin');
        viewModel = AdminUserFormViewModel(userService, sessionService);
        fillForm(role: 'admin');
        when(
          userService.createAdminUser(any),
        ).thenAnswer((_) async => {'success': true});

        await viewModel.saveUser();

        final sent = verify(
          userService.createAdminUser(captureAny),
        ).captured.single;
        expect(sent, {
          'cedula': '1005911792',
          'first_name': 'Ana María',
          'last_name': 'Pérez',
          'phone': '3120000000',
          'email': 'ana@correo.com',
          'password': 'Temporal123',
          'role': 'admin',
          'data_consent': true,
          'is_active': true,
        });
        verifyNoMoreInteractions(userService);
        expect(viewModel.isSuccess, isTrue);
        expect(viewModel.isLoading, isFalse);
        expect(viewModel.errorMessage, isNull);
      },
    );

    test(
      'sends the admin role when the superadmin leaves the selector alone',
      () async {
        signInAs('superadmin');
        viewModel = AdminUserFormViewModel(userService, sessionService);
        fillForm(role: null);
        when(
          userService.createAdminUser(any),
        ).thenAnswer((_) async => {'success': true});

        await viewModel.saveUser();

        final sent =
            verify(userService.createAdminUser(captureAny)).captured.single
                as Map<String, dynamic>;
        expect(sent['role'], 'admin');
      },
    );

    test('calls no service when whoever saves is not a superadmin', () async {
      signInAs('admin');
      viewModel = AdminUserFormViewModel(userService, sessionService);
      fillForm(role: 'tourist');

      await viewModel.saveUser();

      // Neither the superadmin route nor the public sign-up.
      verifyZeroInteractions(userService);
      expect(viewModel.isSuccess, isFalse);
      expect(viewModel.isLoading, isFalse);
    });

    test(
      'exposes the message of the API and stops loading when it rejects',
      () async {
        signInAs('superadmin');
        viewModel = AdminUserFormViewModel(userService, sessionService);
        fillForm();
        when(userService.createAdminUser(any)).thenAnswer(
          (_) async => {
            'success': false,
            'message': 'El correo ya está registrado.',
          },
        );

        await viewModel.saveUser();

        expect(viewModel.errorMessage, 'El correo ya está registrado.');
        expect(viewModel.isSuccess, isFalse);
        expect(viewModel.isLoading, isFalse);
      },
    );
  });

  group('access to the form', () {
    test('waits for the role before offering the creation form', () async {
      signInAs('superadmin');
      viewModel = AdminUserFormViewModel(userService, sessionService);

      expect(viewModel.access, AdminUserFormAccess.checking);

      await viewModel.loadRole();

      expect(viewModel.access, AdminUserFormAccess.granted);
      verify(sessionService.checkExistingSession()).called(1);
    });

    test('denies the creation form to an admin', () async {
      signInAs('admin');
      viewModel = AdminUserFormViewModel(userService, sessionService);

      await viewModel.loadRole();

      expect(viewModel.access, AdminUserFormAccess.denied);
    });

    test('denies the creation form when there is no session left', () async {
      // Without a stored token the session keeps its default role.
      when(sessionService.userRole).thenReturn('tourist');
      when(
        sessionService.checkExistingSession(),
      ).thenAnswer((_) async => false);
      viewModel = AdminUserFormViewModel(userService, sessionService);

      await viewModel.loadRole();

      expect(viewModel.access, AdminUserFormAccess.denied);
    });

    test('tells the screen when the role is known', () async {
      signInAs('admin');
      viewModel = AdminUserFormViewModel(userService, sessionService);
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      await viewModel.loadRole();

      expect(notifications, 1);
    });
  });

  group('editing an account', () {
    test('offers the form to an admin without waiting for the role', () {
      signInAs('admin');
      viewModel = AdminUserFormViewModel(
        userService,
        sessionService,
        userToEdit: existingUser(),
      );

      expect(viewModel.access, AdminUserFormAccess.granted);
    });

    test('lets an admin update the account with what was typed', () async {
      signInAs('admin');
      viewModel = AdminUserFormViewModel(
        userService,
        sessionService,
        userToEdit: existingUser(),
      );
      viewModel.phoneController.text = '3009998877';
      when(
        userService.updateUser(any, any),
      ).thenAnswer((_) async => {'success': true});

      await viewModel.updateUser();

      verify(
        userService.updateUser('100001', {
          'first_name': 'Luis',
          'last_name': 'Rojas',
          'phone': '3009998877',
          'email': 'luis@correo.com',
        }),
      ).called(1);
      expect(viewModel.isSuccess, isTrue);
    });
  });
}
