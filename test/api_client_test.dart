import 'dart:convert';

import 'package:ecotur_app/abstractions/api_client.dart';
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

  group('UserService sign-up payload', () {
    test('carries the accepted terms version and no phone when there is '
        'none', () async {
      answerPostsWith(jsonAnswer(201, {'cedula': '1234567'}));

      await overNetwork(
        () => UserService().registerTourist(
          cedula: '1234567',
          email: 'ana@correo.com',
          password: 'Secreta123',
          firstName: 'Ana',
          lastName: 'Pérez',
          phone: '',
          dataConsent: true,
          acceptedTermsVersion: 'borrador-1',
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
        'data_consent': true,
        'accepted_terms_version': 'borrador-1',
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
          dataConsent: true,
          acceptedTermsVersion: 'borrador-1',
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
  });
}
