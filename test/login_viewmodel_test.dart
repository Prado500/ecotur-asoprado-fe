import 'dart:async';

import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/view_models/login_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'checkout_viewmodel_test.dart' show answered, rejected;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

// The service that signs in is doubled. The session is a real one over
// empty storage: what the sign-in leaves in it is what is being checked.

void main() {
  late MockAuthService authService;
  late SessionService session;
  late LoginViewModel viewModel;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    authService = MockAuthService();
    session = SessionService();
    viewModel = LoginViewModel(authService, session);
  });

  /// Types an address and a password that pass the rules of the form.
  void typeCredentials() {
    viewModel.emailController.text = ' ana@correo.com ';
    viewModel.passwordController.text = 'Secreta123';
  }

  /// Makes the API accept the sign-in with a token that carries [role].
  String apiAcceptsWith(String role) {
    final token = tokenWith({'role': role});
    when(
      authService.login(any, any),
    ).thenAnswer((_) async => answered({'access_token': token}));
    return token;
  }

  test('a sign-in the API accepts keeps the token in the session and gives '
      'back the role it carries', () async {
    final token = apiAcceptsWith('admin');
    typeCredentials();

    final role = await viewModel.performLogin();

    expect(role, 'admin');
    expect(session.isAuthenticated, isTrue);
    expect(session.userRole, 'admin');
    expect(await session.readToken(), token);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.isLoading, isFalse);
    // The address goes without the spaces around it.
    verify(authService.login('ana@correo.com', 'Secreta123')).called(1);
    viewModel.dispose();
  });

  // The API takes them off at the sign-up, and the client does when the
  // password is recovered: whoever types one must be able to get in.
  test('the spaces around the password are not sent', () async {
    apiAcceptsWith('tourist');
    typeCredentials();
    viewModel.passwordController.text = ' Secreta123 ';

    await viewModel.performLogin();

    verify(authService.login('ana@correo.com', 'Secreta123')).called(1);
    expect(session.isAuthenticated, isTrue);
    viewModel.dispose();
  });

  test('while the sign-in is being sent it is loading, and a message from '
      'the attempt before is gone', () async {
    when(
      authService.login(any, any),
    ).thenAnswer((_) async => rejected('Credenciales inválidas.'));
    typeCredentials();
    await viewModel.performLogin();
    expect(viewModel.errorMessage, 'Credenciales inválidas.');

    final answer = Completer<Map<String, dynamic>>();
    when(authService.login(any, any)).thenAnswer((_) => answer.future);
    final signingIn = viewModel.performLogin();

    expect(viewModel.isLoading, isTrue);
    expect(viewModel.errorMessage, isNull);

    answer.complete(answered({'access_token': tokenWith({})}));
    await signingIn;
    expect(viewModel.isLoading, isFalse);
    viewModel.dispose();
  });

  test('a sign-in the API rejects exposes its message and opens no '
      'session', () async {
    when(authService.login(any, any)).thenAnswer(
      (_) async => rejected(
        'Debe verificar su cuenta. Revise su correo electrónico.',
        statusCode: 403,
      ),
    );
    typeCredentials();

    final role = await viewModel.performLogin();

    expect(role, isNull);
    expect(
      viewModel.errorMessage,
      'Debe verificar su cuenta. Revise su correo electrónico.',
    );
    expect(viewModel.isLoading, isFalse);
    expect(session.isAuthenticated, isFalse);
    expect(await session.readToken(), isNull);
    viewModel.dispose();
  });

  test('with the address or the password missing it says so and does not '
      'call the service', () async {
    viewModel.emailController.text = 'ana@correo.com';
    viewModel.passwordController.text = '   ';

    final role = await viewModel.performLogin();

    expect(role, isNull);
    expect(viewModel.errorMessage, isNotEmpty);
    expect(viewModel.isLoading, isFalse);
    expect(session.isAuthenticated, isFalse);
    verifyNever(authService.login(any, any));
    viewModel.dispose();
  });

  test('with an address that is not one it says so and does not call the '
      'service', () async {
    viewModel.emailController.text = 'ana.correo.com';
    viewModel.passwordController.text = 'Secreta123';

    final role = await viewModel.performLogin();

    expect(role, isNull);
    expect(viewModel.errorMessage, isNotEmpty);
    verifyNever(authService.login(any, any));
    viewModel.dispose();
  });

  test('an answer the API gives as good but without a token opens no '
      'session and says the sign-in did not work', () async {
    when(
      authService.login(any, any),
    ).thenAnswer((_) async => answered({'token_type': 'bearer'}));
    typeCredentials();

    final role = await viewModel.performLogin();

    expect(role, isNull);
    expect(viewModel.errorMessage, isNotEmpty);
    expect(viewModel.isLoading, isFalse);
    expect(session.isAuthenticated, isFalse);
    viewModel.dispose();
  });

  test('an answer that arrives after the sign-in was closed opens no '
      'session', () async {
    final answer = Completer<Map<String, dynamic>>();
    when(authService.login(any, any)).thenAnswer((_) => answer.future);
    typeCredentials();
    final signingIn = viewModel.performLogin();

    viewModel.dispose();
    answer.complete(
      answered({
        'access_token': tokenWith({'role': 'tourist'}),
      }),
    );

    expect(await signingIn, isNull);
    expect(session.isAuthenticated, isFalse);
    expect(await session.readToken(), isNull);
  });
}
