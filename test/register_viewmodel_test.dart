import 'dart:async';

import 'package:ecotur_app/view_models/register_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'ui_render_test.mocks.dart';

void main() {
  late MockUserService userService;
  late RegisterViewModel viewModel;

  setUp(() {
    userService = MockUserService();
    viewModel = RegisterViewModel(userService);
  });

  tearDown(() => viewModel.dispose());

  /// What the API answers to the terms request when it goes well.
  Map<String, dynamic> terms(String version, {String text = 'Texto.'}) => {
    'success': true,
    'data': {'version': version, 'text': text},
  };

  /// Leaves the terms loaded, as when the sign-up has just opened.
  Future<void> loadTerms({String version = 'borrador-1'}) async {
    when(userService.fetchTerms()).thenAnswer((_) async => terms(version));
    await viewModel.loadTerms();
  }

  /// Types a form that passes every rule; [phone] stays empty by default.
  void fillForm({String phone = '', String confirmPassword = 'Secreta123'}) {
    viewModel.controllerOf(RegisterField.firstName).text = ' Ana María ';
    viewModel.controllerOf(RegisterField.lastName).text = 'Pérez';
    viewModel.controllerOf(RegisterField.cedula).text = '1234567';
    viewModel.controllerOf(RegisterField.phone).text = phone;
    viewModel.controllerOf(RegisterField.email).text = 'ana@correo.com';
    viewModel.controllerOf(RegisterField.password).text = 'Secreta123';
    viewModel.controllerOf(RegisterField.confirmPassword).text =
        confirmPassword;
  }

  void acceptBoth() {
    viewModel.setTermsAccepted(true);
    viewModel.setDataConsent(true);
  }

  /// Any sign-up request, whatever it carries.
  Future<Map<String, dynamic>> anySignUp() => userService.registerTourist(
    cedula: anyNamed('cedula'),
    email: anyNamed('email'),
    password: anyNamed('password'),
    firstName: anyNamed('firstName'),
    lastName: anyNamed('lastName'),
    phone: anyNamed('phone'),
    dataConsent: anyNamed('dataConsent'),
    acceptedTermsVersion: anyNamed('acceptedTermsVersion'),
  );

  group('terms', () {
    test('exposes the text of the terms once they load', () async {
      when(userService.fetchTerms()).thenAnswer(
        (_) async => terms('borrador-1', text: '1. Uno.\n\n2. Dos.'),
      );

      await viewModel.loadTerms();

      expect(viewModel.termsStatus, TermsStatus.ready);
      expect(viewModel.termsText, '1. Uno.\n\n2. Dos.');
      expect(viewModel.termsAccepted, isFalse);
      expect(viewModel.canSubmit, isTrue);
    });

    test(
      'reports the failure and sends nothing when the terms do not load',
      () async {
        when(userService.fetchTerms()).thenAnswer(
          (_) async => {'success': false, 'message': 'Falla de conexión.'},
        );
        await viewModel.loadTerms();
        fillForm();
        viewModel.setTermsAccepted(true);
        viewModel.setDataConsent(true);

        await viewModel.performRegister();

        expect(viewModel.termsStatus, TermsStatus.failed);
        expect(viewModel.termsText, isNull);
        expect(viewModel.termsAccepted, isFalse);
        expect(viewModel.canSubmit, isFalse);
        verifyNever(anySignUp());
      },
    );

    test('treats terms that arrive without a version as a failure', () async {
      when(userService.fetchTerms()).thenAnswer(
        (_) async => {
          'success': true,
          'data': {'text': 'Texto sin versión.'},
        },
      );

      await viewModel.loadTerms();

      expect(viewModel.termsStatus, TermsStatus.failed);
      expect(viewModel.canSubmit, isFalse);
    });

    test('asks again after a failure and not once they are loaded', () async {
      final answers = [
        {'success': false, 'message': 'Falla de conexión.'},
        terms('borrador-1'),
      ];
      when(
        userService.fetchTerms(),
      ).thenAnswer((_) async => answers.removeAt(0));

      await viewModel.loadTerms();
      await viewModel.loadTerms();
      await viewModel.loadTerms();

      expect(viewModel.termsStatus, TermsStatus.ready);
      verify(userService.fetchTerms()).called(2);
    });
  });

  group('sign-up', () {
    test(
      'sends the version of the loaded terms and leaves an empty phone out',
      () async {
        await loadTerms(version: 'borrador-1');
        fillForm();
        acceptBoth();
        when(anySignUp()).thenAnswer((_) async => {'success': true});

        await viewModel.performRegister();

        verify(
          userService.registerTourist(
            cedula: '1234567',
            email: 'ana@correo.com',
            password: 'Secreta123',
            firstName: 'Ana María',
            lastName: 'Pérez',
            phone: null,
            dataConsent: true,
            acceptedTermsVersion: 'borrador-1',
          ),
        ).called(1);
        expect(viewModel.isSuccess, isTrue);
        expect(viewModel.registeredEmail, 'ana@correo.com');
        expect(viewModel.isLoading, isFalse);
      },
    );

    test('sends the phone when the tourist gave one', () async {
      await loadTerms();
      fillForm(phone: '3001234567');
      acceptBoth();
      when(anySignUp()).thenAnswer((_) async => {'success': true});

      await viewModel.performRegister();

      final sent = verify(
        userService.registerTourist(
          cedula: anyNamed('cedula'),
          email: anyNamed('email'),
          password: anyNamed('password'),
          firstName: anyNamed('firstName'),
          lastName: anyNamed('lastName'),
          phone: captureAnyNamed('phone'),
          dataConsent: anyNamed('dataConsent'),
          acceptedTermsVersion: anyNamed('acceptedTermsVersion'),
        ),
      ).captured;
      expect(sent, ['3001234567']);
    });

    test('calls nothing and says what is missing when only one of the two '
        'acceptances is marked', () async {
      await loadTerms();
      fillForm();
      viewModel.setTermsAccepted(true);

      await viewModel.performRegister();

      verifyNever(anySignUp());
      expect(viewModel.termsError, isNull);
      expect(viewModel.dataConsentError, isNotNull);
      expect(viewModel.isSuccess, isFalse);

      viewModel.setTermsAccepted(false);
      viewModel.setDataConsent(true);
      await viewModel.performRegister();

      verifyNever(anySignUp());
      expect(viewModel.termsError, isNotNull);
      expect(viewModel.dataConsentError, isNull);
    });

    test('calls nothing while the two passwords are not the same', () async {
      await loadTerms();
      fillForm(confirmPassword: 'Secreta124');
      acceptBoth();

      await viewModel.performRegister();

      verifyNever(anySignUp());
      expect(viewModel.firstInvalidField, RegisterField.confirmPassword);
      expect(viewModel.validate(RegisterField.confirmPassword), isNotNull);
      expect(viewModel.validate(RegisterField.password), isNull);
    });

    test('cannot be sent twice while the request is running', () async {
      await loadTerms();
      fillForm();
      acceptBoth();
      final answer = Completer<Map<String, dynamic>>();
      when(anySignUp()).thenAnswer((_) => answer.future);

      final firstAttempt = viewModel.performRegister();
      expect(viewModel.isLoading, isTrue);
      expect(viewModel.canSubmit, isFalse);
      await viewModel.performRegister();
      answer.complete({'success': true});
      await firstAttempt;

      verify(anySignUp()).called(1);
      expect(viewModel.isLoading, isFalse);
    });

    test('a 409 with new terms loads them again, unmarks the acceptance and '
        'sends the new version on the next attempt', () async {
      final answers = [
        terms('borrador-1'),
        terms('borrador-2', text: 'Texto nuevo.'),
      ];
      when(
        userService.fetchTerms(),
      ).thenAnswer((_) async => answers.removeAt(0));
      await viewModel.loadTerms();
      fillForm();
      acceptBoth();
      when(anySignUp()).thenAnswer(
        (_) async => {
          'success': false,
          'message': 'Los términos cambiaron.',
          'statusCode': 409,
        },
      );

      await viewModel.performRegister();

      verify(userService.fetchTerms()).called(2);
      expect(viewModel.isSuccess, isFalse);
      expect(viewModel.termsText, 'Texto nuevo.');
      expect(viewModel.termsAccepted, isFalse);
      expect(viewModel.termsError, isNotNull);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isLoading, isFalse);

      viewModel.setTermsAccepted(true);
      when(anySignUp()).thenAnswer((_) async => {'success': true});
      await viewModel.performRegister();

      final sentVersions = verify(
        userService.registerTourist(
          cedula: anyNamed('cedula'),
          email: anyNamed('email'),
          password: anyNamed('password'),
          firstName: anyNamed('firstName'),
          lastName: anyNamed('lastName'),
          phone: anyNamed('phone'),
          dataConsent: anyNamed('dataConsent'),
          acceptedTermsVersion: captureAnyNamed('acceptedTermsVersion'),
        ),
      ).captured;
      expect(sentVersions, ['borrador-1', 'borrador-2']);
      expect(viewModel.isSuccess, isTrue);
    });

    test('a 409 with the same terms is told with the message of the API and '
        'keeps the acceptance', () async {
      await loadTerms(version: 'borrador-1');
      fillForm();
      acceptBoth();
      when(anySignUp()).thenAnswer(
        (_) async => {
          'success': false,
          'message': 'El correo o la cédula ya están registrados.',
          'statusCode': 409,
        },
      );

      await viewModel.performRegister();

      verify(userService.fetchTerms()).called(2);
      expect(
        viewModel.errorMessage,
        'El correo o la cédula ya están registrados.',
      );
      expect(viewModel.termsAccepted, isTrue);
      expect(viewModel.termsError, isNull);
      expect(viewModel.isSuccess, isFalse);
    });

    test('a 422 flags the input the API rejected until it is edited', () async {
      await loadTerms();
      fillForm();
      acceptBoth();
      when(anySignUp()).thenAnswer(
        (_) async => {
          'success': false,
          'message': "El campo 'documento' es demasiado corto.",
          'statusCode': 422,
          'field': 'cedula',
        },
      );

      await viewModel.performRegister();

      expect(
        viewModel.rejectionOf(RegisterField.cedula),
        "El campo 'documento' es demasiado corto.",
      );
      expect(viewModel.firstRejectedField, RegisterField.cedula);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isSuccess, isFalse);

      viewModel.onFieldEdited(RegisterField.cedula);

      expect(viewModel.rejectionOf(RegisterField.cedula), isNull);
      expect(viewModel.firstRejectedField, isNull);
    });

    test('a 422 about an acceptance is told under its checkbox', () async {
      await loadTerms();
      fillForm();
      acceptBoth();
      when(anySignUp()).thenAnswer(
        (_) async => {
          'success': false,
          'message': "El campo 'términos y condiciones' es obligatorio.",
          'statusCode': 422,
          'field': 'accepted_terms_version',
        },
      );

      await viewModel.performRegister();

      expect(
        viewModel.termsError,
        "El campo 'términos y condiciones' es obligatorio.",
      );
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.firstRejectedField, isNull);
    });

    test('a rejection that names no input goes to the notice of the form, and '
        'editing any input takes it away', () async {
      await loadTerms();
      fillForm();
      acceptBoth();
      when(anySignUp()).thenAnswer(
        (_) async => {
          'success': false,
          'message': 'El correo ya está registrado.',
          'statusCode': 400,
        },
      );

      await viewModel.performRegister();

      expect(viewModel.errorMessage, 'El correo ya está registrado.');
      expect(viewModel.firstRejectedField, isNull);
      expect(viewModel.isSuccess, isFalse);
      expect(viewModel.isLoading, isFalse);

      viewModel.onFieldEdited(RegisterField.email);

      expect(viewModel.errorMessage, isNull);
    });

    test(
      'reset empties the form after a sign-up and keeps the terms',
      () async {
        await loadTerms();
        fillForm();
        acceptBoth();
        when(anySignUp()).thenAnswer((_) async => {'success': true});
        await viewModel.performRegister();

        viewModel.reset();

        expect(viewModel.isSuccess, isFalse);
        expect(viewModel.controllerOf(RegisterField.email).text, isEmpty);
        expect(viewModel.controllerOf(RegisterField.password).text, isEmpty);
        expect(viewModel.termsAccepted, isFalse);
        expect(viewModel.dataConsent, isFalse);
        expect(viewModel.termsStatus, TermsStatus.ready);
        expect(viewModel.canSubmit, isTrue);
      },
    );
  });
}
