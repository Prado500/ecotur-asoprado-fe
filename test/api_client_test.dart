import 'dart:async';
import 'dart:convert';

import 'package:ecotur_app/abstractions/api_client.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/services/user_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart';

// The network is the only thing doubled here: the real ApiClient and the real
// UserService run against it.
@GenerateMocks([http.Client])
void main() {
  late MockClient network;

  setUpAll(() {
    dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    network = MockClient();
  });

  /// An answer of the API with [body] as JSON, in UTF-8 as the API sends it.
  http.Response jsonAnswer(int statusCode, Object body) => http.Response.bytes(
    utf8.encode(json.encode(body)),
    statusCode,
    headers: {'content-type': 'application/json'},
  );

  void answerPostsWith(http.Response response) {
    when(
      network.post(
        any,
        headers: anyNamed('headers'),
        body: anyNamed('body'),
        encoding: anyNamed('encoding'),
      ),
    ).thenAnswer((_) async => response);
  }

  void answerGetsWith(http.Response response) {
    when(
      network.get(any, headers: anyNamed('headers')),
    ).thenAnswer((_) async => response);
  }

  /// A session of its own, signed in with [token], as the application has one
  /// after a sign-in.
  Future<SessionService> signedInSession(String token) async {
    final session = SessionService();
    await session.establishSession(token);
    return session;
  }

  /// Runs [request] with the doubled network in place of the real one.
  Future<T> overNetwork<T>(Future<T> Function() request) =>
      http.runWithClient(request, () => network);

  /// The JSON body of the only POST that went out, and where it went.
  (Uri, Map<String, dynamic>) sentPost() {
    final captured = verify(
      network.post(
        captureAny,
        headers: anyNamed('headers'),
        body: captureAnyNamed('body'),
        encoding: anyNamed('encoding'),
      ),
    ).captured;
    return (
      captured[0] as Uri,
      json.decode(captured[1] as String) as Map<String, dynamic>,
    );
  }

  group('ApiClient error answers', () {
    test('a 422 with "detalle" gives the message, the status code and the '
        'rejected input', () async {
      answerPostsWith(
        jsonAnswer(422, {
          'detalle': [
            {
              'raw_field': 'cedula',
              'message': "El campo 'documento' es demasiado corto.",
            },
          ],
        }),
      );

      final result = await overNetwork(
        () => ApiClient().post('/usuarios/registro', {'cedula': '123'}),
      );

      expect(result['success'], isFalse);
      expect(result['message'], "El campo 'documento' es demasiado corto.");
      expect(result['statusCode'], 422);
      expect(result['field'], 'cedula');
    });

    test('a 409 with "detail" gives the message and the status code, and no '
        'input', () async {
      answerPostsWith(
        jsonAnswer(409, {
          'detail': 'Los términos y condiciones cambiaron. Acéptalos de nuevo.',
        }),
      );

      final result = await overNetwork(
        () => ApiClient().post('/usuarios/registro', {'cedula': '1234567'}),
      );

      expect(result['success'], isFalse);
      expect(
        result['message'],
        'Los términos y condiciones cambiaron. Acéptalos de nuevo.',
      );
      expect(result['statusCode'], 409);
      expect(result['field'], isNull);
    });

    test(
      'an error whose body is not JSON still gives its status code',
      () async {
        answerPostsWith(http.Response('<html>Bad Gateway</html>', 502));

        final result = await overNetwork(
          () => ApiClient().post('/usuarios/registro', {'cedula': '1234567'}),
        );

        expect(result['success'], isFalse);
        expect(result['message'], isA<String>());
        expect(result['statusCode'], 502);
        expect(result['field'], isNull);
      },
    );

    test('a 201 still gives only the decoded data', () async {
      answerPostsWith(jsonAnswer(201, {'cedula': '1234567'}));

      final result = await overNetwork(
        () => ApiClient().post('/usuarios/registro', {'cedula': '1234567'}),
      );

      expect(result, {
        'success': true,
        'data': {'cedula': '1234567'},
      });
    });
  });

  group('ApiClient and the session', () {
    test('a request sends the stored token as a bearer token', () async {
      final session = await signedInSession('stored-token');
      answerGetsWith(jsonAnswer(200, {'cedula': '1234567'}));

      await overNetwork(
        () => ApiClient(session: session).get('/usuarios/mi-perfil'),
      );

      final headers =
          verify(
                network.get(any, headers: captureAnyNamed('headers')),
              ).captured.single
              as Map<String, String>;
      expect(headers['Authorization'], 'Bearer stored-token');
    });

    test('a 401 to a request that carried the token closes the session, '
        'erases the token and still gives the error', () async {
      final session = await signedInSession('rejected-token');
      answerGetsWith(
        jsonAnswer(401, {'detail': 'Su sesión ha expirado. Ingrese de nuevo.'}),
      );

      final result = await overNetwork(
        () => ApiClient(session: session).get('/usuarios/mi-perfil'),
      );

      expect(session.isAuthenticated, isFalse);
      expect(session.sessionExpired, isTrue);
      expect(await SessionService().readToken(), isNull);
      expect(result['success'], isFalse);
      expect(result['statusCode'], 401);
      expect(result['message'], 'Su sesión ha expirado. Ingrese de nuevo.');
    });

    test('a 401 to a request without a token, such as a wrong password, '
        'marks nothing', () async {
      final session = SessionService();
      var notifications = 0;
      session.addListener(() => notifications++);
      answerPostsWith(jsonAnswer(401, {'detail': 'Credenciales incorrectas.'}));

      final result = await overNetwork(
        () => ApiClient(session: session).post('/usuarios/login', {
          'email': 'ana@correo.com',
          'password': 'equivocada',
        }),
      );

      expect(session.sessionExpired, isFalse);
      expect(notifications, 0);
      expect(result['statusCode'], 401);
      expect(result['message'], 'Credenciales incorrectas.');
    });

    test('any other error to a request that carried the token keeps the '
        'session open', () async {
      final session = await signedInSession('valid-token');
      answerGetsWith(jsonAnswer(403, {'detail': 'No tiene permisos.'}));

      final result = await overNetwork(
        () => ApiClient(session: session).get('/usuarios/'),
      );

      expect(result['statusCode'], 403);
      expect(session.isAuthenticated, isTrue);
      expect(session.sessionExpired, isFalse);
      expect(await session.readToken(), 'valid-token');
    });
  });

  group('ApiClient when no answer can be read', () {
    test('a request that gets no response gives a message and no status '
        'code', () async {
      when(
        network.get(any, headers: anyNamed('headers')),
      ).thenThrow(http.ClientException('XMLHttpRequest error.'));

      final result = await overNetwork(
        () => ApiClient(session: SessionService()).get('/servicios/'),
      );

      expect(result['success'], isFalse);
      expect(result['message'], isA<String>());
      expect(result.containsKey('statusCode'), isFalse);
    });

    test('a 200 whose body is not JSON gives its status code and its own '
        'message, not the one of no response', () async {
      final client = ApiClient(session: SessionService());
      answerGetsWith(http.Response('<html>OK</html>', 200));
      final unreadable = await overNetwork(() => client.get('/servicios/'));
      when(
        network.get(any, headers: anyNamed('headers')),
      ).thenThrow(http.ClientException('XMLHttpRequest error.'));
      final noResponse = await overNetwork(() => client.get('/servicios/'));

      expect(unreadable['success'], isFalse);
      expect(unreadable['statusCode'], 200);
      expect(unreadable['message'], contains('200'));
      expect(unreadable['message'], isNot(noResponse['message']));
    });
  });

  // These are widget tests only for their clock, which moves when it is told
  // to: nobody waits for thirty seconds.
  group('ApiClient when the answer takes long', () {
    /// The answer the network is still working on.
    late Completer<http.Response> answer;

    /// Leaves every kind of request waiting for [answer].
    setUp(() {
      answer = Completer();
      when(
        network.get(any, headers: anyNamed('headers')),
      ).thenAnswer((_) => answer.future);
      for (final send in [network.post, network.put, network.patch]) {
        when(
          send(
            any,
            headers: anyNamed('headers'),
            body: anyNamed('body'),
            encoding: anyNamed('encoding'),
          ),
        ).thenAnswer((_) => answer.future);
      }
      when(
        network.delete(
          any,
          headers: anyNamed('headers'),
          body: anyNamed('body'),
          encoding: anyNamed('encoding'),
        ),
      ).thenAnswer((_) => answer.future);
    });

    for (final (method, send)
        in <(String, Future<Map<String, dynamic>> Function(ApiClient))>[
          ('GET', (client) => client.get('/reservas/mias')),
          ('POST', (client) => client.post('/reservas/', {})),
          ('PUT', (client) => client.put('/servicios/8', {})),
          ('PATCH', (client) => client.patch('/usuarios/mi-perfil')),
          ('DELETE', (client) => client.delete('/servicios/8')),
        ]) {
      testWidgets('a $method that is never answered ends after 30 seconds, as '
          'a request that gets no response', (tester) async {
        final client = ApiClient(session: SessionService());
        Map<String, dynamic>? result;
        unawaited(
          overNetwork(() => send(client)).then((value) => result = value),
        );

        await tester.pump(const Duration(seconds: 29));
        expect(result, isNull);
        await tester.pump(const Duration(seconds: 1));

        when(
          network.get(any, headers: anyNamed('headers')),
        ).thenThrow(http.ClientException('XMLHttpRequest error.'));
        final noResponse = await overNetwork(() => client.get('/servicios/'));
        expect(result, noResponse);
        expect(result!.containsKey('statusCode'), isFalse);
      });
    }

    testWidgets('one that is answered after 29 seconds arrives', (
      tester,
    ) async {
      // Made here, and not in setUp, to be completed on the clock of the test.
      answer = Completer();
      Map<String, dynamic>? result;
      unawaited(
        overNetwork(
          () => ApiClient(session: SessionService()).get('/servicios/'),
        ).then((value) => result = value),
      );

      await tester.pump(const Duration(seconds: 29));
      answer.complete(jsonAnswer(200, {'total': 1}));
      await tester.pump();

      expect(result, {
        'success': true,
        'data': {'total': 1},
      });
    });
  });

  group('UserService sign-up payload', () {
    test('carries the two accepted versions and nothing else, without a '
        'phone when there is none', () async {
      answerPostsWith(jsonAnswer(201, {'cedula': '1234567'}));

      await overNetwork(
        () => UserService().registerTourist(
          cedula: '1234567',
          email: 'ana@correo.com',
          password: 'Secreta123',
          firstName: 'Ana',
          lastName: 'Pérez',
          phone: '',
          acceptedTermsVersion: 'borrador-1',
          acceptedPrivacyPolicyVersion: 'politica-3',
        ),
      );

      final (uri, body) = sentPost();
      expect(uri.path, '/usuarios/registro');
      expect(body, {
        'cedula': '1234567',
        'email': 'ana@correo.com',
        'password': 'Secreta123',
        'first_name': 'Ana',
        'last_name': 'Pérez',
        'accepted_terms_version': 'borrador-1',
        'accepted_privacy_policy_version': 'politica-3',
      });
    });

    test('carries the phone when there is one', () async {
      answerPostsWith(jsonAnswer(201, {'cedula': '1234567'}));

      await overNetwork(
        () => UserService().registerTourist(
          cedula: '1234567',
          email: 'ana@correo.com',
          password: 'Secreta123',
          firstName: 'Ana',
          lastName: 'Pérez',
          phone: '3001234567',
          acceptedTermsVersion: 'borrador-1',
          acceptedPrivacyPolicyVersion: 'politica-3',
        ),
      );

      final (_, body) = sentPost();
      expect(body['phone'], '3001234567');
    });

    test('asks for the terms on their public route', () async {
      when(network.get(any, headers: anyNamed('headers'))).thenAnswer(
        (_) async =>
            jsonAnswer(200, {'version': 'borrador-1', 'text': '1. Uno.'}),
      );

      final result = await overNetwork(() => UserService().fetchTerms());

      final uri =
          verify(
                network.get(captureAny, headers: anyNamed('headers')),
              ).captured.single
              as Uri;
      expect(uri.path, '/usuarios/terminos');
      expect(result, {
        'success': true,
        'data': {'version': 'borrador-1', 'text': '1. Uno.'},
      });
    });

    test('asks for the data policy on its public route', () async {
      answerGetsWith(
        jsonAnswer(200, {'version': 'politica-3', 'text': '1. Datos.'}),
      );

      final result = await overNetwork(
        () => UserService().fetchPrivacyPolicy(),
      );

      final uri =
          verify(
                network.get(captureAny, headers: anyNamed('headers')),
              ).captured.single
              as Uri;
      expect(uri.path, '/usuarios/politica-de-datos');
      expect(result, {
        'success': true,
        'data': {'version': 'politica-3', 'text': '1. Datos.'},
      });
    });
  });
}
