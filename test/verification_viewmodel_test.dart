import 'dart:async';

import 'package:ecotur_app/view_models/verification_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'checkout_viewmodel_test.dart' show answered, rejected;
import 'ui_render_test.mocks.dart';

void main() {
  const token = 'token-del-enlace';

  late MockAuthService authService;
  late VerificationViewModel viewModel;

  setUp(() {
    authService = MockAuthService();
    viewModel = VerificationViewModel(authService, token: token);
  });

  tearDown(() => viewModel.dispose());

  group('verifying', () {
    test('a 200 exposes the message the API wrote', () async {
      when(authService.verifyEmail(any)).thenAnswer(
        (_) async => answered({'message': 'Correo verificado correctamente.'}),
      );

      await viewModel.performVerification();

      expect(viewModel.isVerified, isTrue);
      expect(viewModel.verifiedMessage, 'Correo verificado correctamente.');
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.offersResend, isFalse);
      expect(viewModel.isLoading, isFalse);
      verify(authService.verifyEmail(token)).called(1);
    });

    test('a 200 without a message is still a verification, told without '
        'the words of the API', () async {
      when(
        authService.verifyEmail(any),
      ).thenAnswer((_) async => answered(<String, dynamic>{}));

      await viewModel.performVerification();

      expect(viewModel.isVerified, isTrue);
      expect(viewModel.verifiedMessage, isNotEmpty);
      expect(viewModel.errorMessage, isNull);
    });

    test('a link the API rejects exposes its message and offers to ask for '
        'another link', () async {
      when(authService.verifyEmail(any)).thenAnswer(
        (_) async => rejected(
          'El enlace de verificación ha expirado. Por favor solicite uno '
          'nuevo.',
          statusCode: 400,
        ),
      );
      expect(viewModel.offersResend, isFalse);

      await viewModel.performVerification();

      expect(viewModel.isVerified, isFalse);
      expect(viewModel.verifiedMessage, isNull);
      expect(
        viewModel.errorMessage,
        'El enlace de verificación ha expirado. Por favor solicite uno nuevo.',
      );
      expect(viewModel.offersResend, isTrue);
      expect(viewModel.isLoading, isFalse);
    });

    test('without an answer the reason stays and no other link is offered: '
        'this one may still be good', () async {
      when(authService.verifyEmail(any)).thenAnswer(
        (_) async => rejected('No recibimos respuesta del servidor.'),
      );

      await viewModel.performVerification();

      expect(viewModel.errorMessage, 'No recibimos respuesta del servidor.');
      expect(viewModel.offersResend, isFalse);
      expect(viewModel.isVerified, isFalse);
      expect(viewModel.isLoading, isFalse);
    });

    test('with a 500 the reason stays and no other link is offered, and '
        'trying again can still verify', () async {
      when(authService.verifyEmail(any)).thenAnswer(
        (_) async => rejected('Error en el servidor.', statusCode: 500),
      );

      await viewModel.performVerification();

      expect(viewModel.errorMessage, 'Error en el servidor.');
      expect(viewModel.offersResend, isFalse);

      when(
        authService.verifyEmail(any),
      ).thenAnswer((_) async => answered({'message': 'Listo.'}));
      await viewModel.performVerification();

      expect(viewModel.isVerified, isTrue);
      expect(viewModel.errorMessage, isNull);
    });

    test('while the token is being sent it is loading and is not sent '
        'twice', () async {
      final answer = Completer<Map<String, dynamic>>();
      when(authService.verifyEmail(any)).thenAnswer((_) => answer.future);

      final verifying = viewModel.performVerification();
      await viewModel.performVerification();

      expect(viewModel.isLoading, isTrue);
      answer.complete(answered({'message': 'Listo.'}));
      await verifying;
      expect(viewModel.isLoading, isFalse);
      verify(authService.verifyEmail(token)).called(1);
    });
  });

  group('asking for another link', () {
    test('a request the API takes exposes its message', () async {
      when(authService.resendVerification(any)).thenAnswer(
        (_) async => answered({
          'success': true,
          'message': 'Si el correo está registrado, enviaremos otro enlace.',
        }),
      );

      await viewModel.resendVerification(' ana@correo.com ');

      expect(
        viewModel.resendMessage,
        'Si el correo está registrado, enviaremos otro enlace.',
      );
      expect(viewModel.resendError, isNull);
      expect(viewModel.isResending, isFalse);
      // The address goes without the spaces around it.
      verify(authService.resendVerification('ana@correo.com')).called(1);
    });

    test('a request that gets no answer exposes why, and no message of the '
        'API', () async {
      when(authService.resendVerification(any)).thenAnswer(
        (_) async => rejected('No recibimos respuesta del servidor.'),
      );

      await viewModel.resendVerification('ana@correo.com');

      expect(viewModel.resendError, 'No recibimos respuesta del servidor.');
      expect(viewModel.resendMessage, isNull);
      expect(viewModel.isResending, isFalse);
    });

    test('an address that is not one is not sent, and the form says '
        'so', () async {
      await viewModel.resendVerification('ana.correo.com');
      expect(viewModel.resendError, isNotEmpty);

      await viewModel.resendVerification('   ');
      expect(viewModel.resendError, isNotEmpty);

      expect(viewModel.resendMessage, isNull);
      verifyNever(authService.resendVerification(any));
    });

    test('asking again forgets what the request before left', () async {
      when(
        authService.resendVerification(any),
      ).thenAnswer((_) async => rejected('Falla.'));
      await viewModel.resendVerification('ana@correo.com');
      expect(viewModel.resendError, 'Falla.');

      when(
        authService.resendVerification(any),
      ).thenAnswer((_) async => answered({'message': 'Recibido.'}));
      await viewModel.resendVerification('ana@correo.com');

      expect(viewModel.resendError, isNull);
      expect(viewModel.resendMessage, 'Recibido.');
    });

    test('the sign-in, which has no token, can ask for another link '
        'too', () async {
      final withoutToken = VerificationViewModel(authService);
      addTearDown(withoutToken.dispose);
      when(
        authService.resendVerification(any),
      ).thenAnswer((_) async => answered({'message': 'Recibido.'}));

      await withoutToken.resendVerification('ana@correo.com');

      expect(withoutToken.resendMessage, 'Recibido.');
      expect(withoutToken.resendError, isNull);
      verify(authService.resendVerification('ana@correo.com')).called(1);
    });
  });
}
