import 'dart:async';
import 'dart:convert';

import 'package:ecotur_app/services/auth_service.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/view_models/password_reset_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart' show MockClient;
import 'checkout_viewmodel_test.dart' show answered, rejected;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

// The service that sends the requests is doubled. The session is a real one
// over empty storage: what is left in it is part of what is being checked.

void main() {
  const token = 'token-del-enlace';
  const password = 'Secreta123';

  late MockAuthService authService;
  late SessionService session;
  late PasswordResetViewModel viewModel;

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    authService = MockAuthService();
    session = SessionService();
    viewModel = PasswordResetViewModel(authService, session, token: token);
  });

  group('asking for the link', () {
    /// Makes the API give [answer] to every request for a link.
    void apiAnswers(Map<String, dynamic> answer) {
      when(
        authService.requestPasswordReset(any),
      ).thenAnswer((_) async => answer);
    }

    tearDown(() => viewModel.dispose());

    test('a request the API takes exposes its message, and the address goes '
        'without the spaces around it', () async {
      const message = 'Si el correo tiene una cuenta, le llegará un enlace.';
      apiAnswers(answered({'success': true, 'message': message}));

      await viewModel.requestLink(' ana@correo.com ');

      expect(viewModel.requestMessage, message);
      expect(viewModel.requestError, isNull);
      expect(viewModel.isRequesting, isFalse);
      verify(authService.requestPasswordReset('ana@correo.com')).called(1);
    });

    test('an address that is not one is not sent, and the reason is '
        'given', () async {
      await viewModel.requestLink('ana.correo.com');

      expect(viewModel.requestError, isNotEmpty);
      expect(viewModel.requestMessage, isNull);
      verifyNever(authService.requestPasswordReset(any));
    });

    test('a request that gets no answer exposes why, and asking again '
        'forgets it', () async {
      apiAnswers(rejected('No recibimos respuesta.'));
      await viewModel.requestLink('ana@correo.com');

      expect(viewModel.requestError, 'No recibimos respuesta.');
      expect(viewModel.requestMessage, isNull);
      expect(viewModel.isRequesting, isFalse);

      apiAnswers(answered({'message': 'Recibido.'}));
      await viewModel.requestLink('ana@correo.com');

      expect(viewModel.requestError, isNull);
      expect(viewModel.requestMessage, 'Recibido.');
    });
  });

  group('setting the new password', () {
    /// Makes the API give [answer] to every attempt.
    void apiAnswers(Map<String, dynamic> answer) {
      when(
        authService.resetPassword(
          token: anyNamed('token'),
          newPassword: anyNamed('newPassword'),
        ),
      ).thenAnswer((_) async => answer);
    }

    /// Sends [typed] as the new password, typed the same way twice unless a
    /// [confirmation] is given.
    Future<void> change([String typed = password, String? confirmation]) =>
        viewModel.changePassword(
          password: typed,
          confirmation: confirmation ?? typed,
        );

    /// How many times [sent] went to the API with the token of the link.
    void expectSent(String sent, {required int times}) => verify(
      authService.resetPassword(token: token, newPassword: sent),
    ).called(times);

    /// Checks that nothing went to the API.
    void expectNothingSent() => verifyNever(
      authService.resetPassword(
        token: anyNamed('token'),
        newPassword: anyNamed('newPassword'),
      ),
    );

    test('a 200 exposes the message of the API and closes the session of '
        'the device, without the mark of one the API ended', () async {
      await session.establishSession(tokenWith({'role': 'tourist'}));
      apiAnswers(answered({'success': true, 'message': 'Listo.'}));

      await change();

      expect(viewModel.isChanged, isTrue);
      expect(viewModel.changedMessage, 'Listo.');
      expect(viewModel.changeError, isNull);
      expect(viewModel.isChanging, isFalse);
      expect(session.isAuthenticated, isFalse);
      expect(await session.readToken(), isNull);
      expect(session.sessionExpired, isFalse);
      expectSent(password, times: 1);
      viewModel.dispose();
    });

    test('a 200 without a message is still a change, told without the words '
        'of the API', () async {
      apiAnswers(answered(<String, dynamic>{}));

      await change();

      expect(viewModel.isChanged, isTrue);
      expect(viewModel.changedMessage, isNotEmpty);
      viewModel.dispose();
    });

    test('the spaces around it are not sent, and do not make the second '
        'typing another one', () async {
      apiAnswers(answered({'message': 'Listo.'}));

      await change(' $password ', password);

      expectSent(password, times: 1);
      viewModel.dispose();
    });

    test('one that misses a rule, or typed differently the second time, is '
        'not sent', () async {
      await change('corta');
      await change(password, 'Secreta124');

      expectNothingSent();
      expect(viewModel.isChanging, isFalse);
      viewModel.dispose();
    });

    for (final (name, answer) in [
      ('a 400', rejected('El enlace venció.', statusCode: 400)),
      (
        'a 422 of the token',
        {...rejected('El enlace venció.', statusCode: 422), 'field': 'token'},
      ),
    ]) {
      test('$name exposes its message, asks for another link and leaves the '
          'session alone', () async {
        await session.establishSession(tokenWith({'role': 'tourist'}));
        apiAnswers(answer);

        await change();

        expect(viewModel.changeError, 'El enlace venció.');
        expect(viewModel.isLinkRejected, isTrue);
        expect(viewModel.isChanged, isFalse);
        expect(viewModel.isChanging, isFalse);
        expect(session.isAuthenticated, isTrue);
        viewModel.dispose();
      });
    }

    test('a 422 of the password stays with that password, which is not sent '
        'again; another one is', () async {
      apiAnswers({
        ...rejected('Es demasiado larga.', statusCode: 422),
        'field': 'new_password',
      });

      await change();

      expect(viewModel.validatePassword(password), 'Es demasiado larga.');
      expect(viewModel.validatePassword(' $password '), 'Es demasiado larga.');
      // The link is still good, and nothing else went wrong.
      expect(viewModel.isLinkRejected, isFalse);
      expect(viewModel.changeError, isNull);

      await change();
      expectSent(password, times: 1);

      apiAnswers(answered({'message': 'Listo.'}));
      expect(viewModel.validatePassword('Otra12345'), isNull);
      await change('Otra12345');

      expectSent('Otra12345', times: 1);
      expect(viewModel.isChanged, isTrue);
      viewModel.dispose();
    });

    for (final (name, statusCode) in [
      ('without an answer', null),
      ('with a 500', 500),
    ]) {
      test('$name the reason is given, no other link is asked for, and '
          'trying again can still change it', () async {
        await session.establishSession(tokenWith({'role': 'tourist'}));
        apiAnswers(rejected('Sin respuesta.', statusCode: statusCode));

        await change();

        expect(viewModel.changeError, 'Sin respuesta.');
        expect(viewModel.isLinkRejected, isFalse);
        expect(viewModel.isChanged, isFalse);
        expect(session.isAuthenticated, isTrue);

        apiAnswers(answered({'message': 'Listo.'}));
        await change();

        expect(viewModel.changeError, isNull);
        expect(viewModel.isChanged, isTrue);
        expectSent(password, times: 2);
        viewModel.dispose();
      });
    }

    test('while it is being sent it is not sent twice, and an answer that '
        'arrives after the page was closed still closes the '
        'session', () async {
      await session.establishSession(tokenWith({'role': 'tourist'}));
      final answer = Completer<Map<String, dynamic>>();
      when(
        authService.resetPassword(
          token: anyNamed('token'),
          newPassword: anyNamed('newPassword'),
        ),
      ).thenAnswer((_) => answer.future);

      final changing = change();
      await change();

      expect(viewModel.isChanging, isTrue);
      expectSent(password, times: 1);

      viewModel.dispose();
      answer.complete(answered({'message': 'Listo.'}));
      await changing;

      expect(session.isAuthenticated, isFalse);
      expect(await session.readToken(), isNull);
    });
  });

  group('over the network', () {
    test('each request goes to its own route, with the names the API gives '
        'its values', () async {
      dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
      final sent = <(String, Object?)>[];
      final network = MockClient();
      when(
        network.post(
          any,
          headers: anyNamed('headers'),
          body: anyNamed('body'),
          encoding: anyNamed('encoding'),
        ),
      ).thenAnswer((invocation) async {
        sent.add((
          (invocation.positionalArguments.first as Uri).path,
          json.decode(invocation.namedArguments[#body] as String),
        ));
        return http.Response('{"success": true, "message": "Listo."}', 200);
      });
      final overTheWire = PasswordResetViewModel(
        AuthService(),
        session,
        token: token,
      );
      addTearDown(overTheWire.dispose);

      await http.runWithClient(() async {
        await overTheWire.requestLink('ana@correo.com');
        await overTheWire.changePassword(
          password: password,
          confirmation: password,
        );
      }, () => network);

      final [(requestPath, requestBody), (changePath, changeBody)] = sent;
      expect(requestPath, '/usuarios/recuperar-contrasena');
      expect(requestBody, {'email': 'ana@correo.com'});
      expect(changePath, '/usuarios/restablecer-contrasena');
      expect(changeBody, {'token': token, 'new_password': password});
      expect(overTheWire.changedMessage, 'Listo.');
      viewModel.dispose();
    });
  });
}
