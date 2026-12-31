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

  /// What the API answers to the request of either text when it goes well.
  Map<String, dynamic> legalText(String version, {String text = 'Texto.'}) => {
    'success': true,
    'data': {'version': version, 'text': text},
  };

  /// What a request that did not go well gives.
  Map<String, dynamic> failure(
    String message, {
    int? statusCode,
    String? field,
  }) => {
    'success': false,
    'message': message,
    'statusCode': ?statusCode,
    'field': ?field,
  };

  /// Makes the API answer each request of the terms with the next of
  /// [answers], and with the last one from there on.
  void answerTermsWith(List<Map<String, dynamic>> answers) {
    final pending = [...answers];
    when(userService.fetchTerms()).thenAnswer(
      (_) async => pending.length > 1 ? pending.removeAt(0) : pending.single,
    );
  }

  /// The same as [answerTermsWith], for the data policy.
  void answerPolicyWith(List<Map<String, dynamic>> answers) {
    final pending = [...answers];
    when(userService.fetchPrivacyPolicy()).thenAnswer(
      (_) async => pending.length > 1 ? pending.removeAt(0) : pending.single,
    );
  }

  /// Leaves the two texts loaded, as when the sign-up has just opened.
  Future<void> loadTexts({
    String termsVersion = 'borrador-1',
    String policyVersion = 'politica-1',
  }) async {
    answerTermsWith([legalText(termsVersion)]);
    answerPolicyWith([legalText(policyVersion)]);
    await viewModel.loadTexts();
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
    acceptedTermsVersion: anyNamed('acceptedTermsVersion'),
    acceptedPrivacyPolicyVersion: anyNamed('acceptedPrivacyPolicyVersion'),
  );

  group('texts', () {
    test(
      'exposes the two texts once they load, with nothing accepted',
      () async {
        answerTermsWith([legalText('borrador-1', text: '1. Uno.\n\n2. Dos.')]);
        answerPolicyWith([legalText('politica-1', text: '1. Datos.')]);

        await viewModel.loadTexts();

        expect(viewModel.textsStatus, LegalTextsStatus.ready);
        expect(viewModel.termsText, '1. Uno.\n\n2. Dos.');
        expect(viewModel.policyText, '1. Datos.');
        expect(viewModel.termsAccepted, isFalse);
        expect(viewModel.dataConsent, isFalse);
        expect(viewModel.canSubmit, isTrue);
      },
    );

    test('is loading until the two texts are here', () async {
      final policy = Completer<Map<String, dynamic>>();
      answerTermsWith([legalText('borrador-1')]);
      when(userService.fetchPrivacyPolicy()).thenAnswer((_) => policy.future);

      final loading = viewModel.loadTexts();
      await pumpEventQueue();

      expect(viewModel.textsStatus, LegalTextsStatus.loading);
      expect(viewModel.canSubmit, isFalse);

      policy.complete(legalText('politica-1'));
      await loading;

      expect(viewModel.textsStatus, LegalTextsStatus.ready);
    });

    test(
      'reports the failure and sends nothing when the terms do not load',
      () async {
        answerTermsWith([failure('Falla de conexión.')]);
        answerPolicyWith([legalText('politica-1')]);
        await viewModel.loadTexts();
        fillForm();
        acceptBoth();

        await viewModel.performRegister();

        expect(viewModel.textsStatus, LegalTextsStatus.failed);
        expect(viewModel.termsText, isNull);
        expect(viewModel.termsAccepted, isFalse);
        expect(viewModel.canSubmit, isFalse);
        verifyNever(anySignUp());
      },
    );

    test('when the policy does not load neither box can be marked nor the '
        'sign-up sent, and trying again brings it', () async {
      answerTermsWith([legalText('borrador-1')]);
      answerPolicyWith([
        failure('Falla de conexión.'),
        legalText('politica-1', text: 'Datos.'),
      ]);
      await viewModel.loadTexts();
      fillForm();
      acceptBoth();

      await viewModel.performRegister();

      expect(viewModel.textsStatus, LegalTextsStatus.failed);
      expect(viewModel.termsAccepted, isFalse);
      expect(viewModel.dataConsent, isFalse);
      expect(viewModel.canSubmit, isFalse);
      verifyNever(anySignUp());

      await viewModel.loadTexts();

      expect(viewModel.textsStatus, LegalTextsStatus.ready);
      expect(viewModel.policyText, 'Datos.');
      expect(viewModel.canSubmit, isTrue);
    });

    test('treats terms that arrive without a version as a failure', () async {
      answerTermsWith([
        {
          'success': true,
          'data': {'text': 'Texto sin versión.'},
        },
      ]);
      answerPolicyWith([legalText('politica-1')]);

      await viewModel.loadTexts();

      expect(viewModel.textsStatus, LegalTextsStatus.failed);
      expect(viewModel.canSubmit, isFalse);
    });

    test('asks again after a failure and not once they are loaded', () async {
      answerTermsWith([failure('Falla de conexión.'), legalText('borrador-1')]);
      answerPolicyWith([legalText('politica-1')]);

      await viewModel.loadTexts();
      await viewModel.loadTexts();
      await viewModel.loadTexts();

      expect(viewModel.textsStatus, LegalTextsStatus.ready);
      verify(userService.fetchTerms()).called(2);
      verify(userService.fetchPrivacyPolicy()).called(2);
    });
  });

  group('sign-up', () {
    test('sends the versions of the two loaded texts and leaves an empty phone '
        'out', () async {
      await loadTexts(termsVersion: 'borrador-1', policyVersion: 'politica-1');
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
          acceptedTermsVersion: 'borrador-1',
          acceptedPrivacyPolicyVersion: 'politica-1',
        ),
      ).called(1);
      expect(viewModel.isSuccess, isTrue);
      expect(viewModel.registeredEmail, 'ana@correo.com');
      expect(viewModel.isLoading, isFalse);
    });

    test('sends the phone when the tourist gave one', () async {
      await loadTexts();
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
          acceptedTermsVersion: anyNamed('acceptedTermsVersion'),
          acceptedPrivacyPolicyVersion: anyNamed(
            'acceptedPrivacyPolicyVersion',
          ),
        ),
      ).captured;
      expect(sent, ['3001234567']);
    });

    test('calls nothing and says what is missing when only one of the two '
        'acceptances is marked', () async {
      await loadTexts();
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
      await loadTexts();
      fillForm(confirmPassword: 'Secreta124');
      acceptBoth();

      await viewModel.performRegister();

      verifyNever(anySignUp());
      expect(viewModel.firstInvalidField, RegisterField.confirmPassword);
      expect(viewModel.validate(RegisterField.confirmPassword), isNotNull);
      expect(viewModel.validate(RegisterField.password), isNull);
    });

    test('cannot be sent twice while the request is running', () async {
      await loadTexts();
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

    /// Loads the texts and sends a sign-up that the API answers with a 409,
    /// after which it serves [latestTerms] and [latestPolicy].
    Future<void> signUpWithConflict({
      required Map<String, dynamic> latestTerms,
      required Map<String, dynamic> latestPolicy,
      String message = 'Los términos cambiaron.',
    }) async {
      answerTermsWith([legalText('borrador-1'), latestTerms]);
      answerPolicyWith([legalText('politica-1'), latestPolicy]);
      await viewModel.loadTexts();
      fillForm();
      acceptBoth();
      when(
        anySignUp(),
      ).thenAnswer((_) async => failure(message, statusCode: 409));

      await viewModel.performRegister();
    }

    test('a 409 with new terms loads them again, unmarks only their '
        'acceptance and sends the new version on the next attempt', () async {
      await signUpWithConflict(
        latestTerms: legalText('borrador-2', text: 'Texto nuevo.'),
        latestPolicy: legalText('politica-1'),
      );

      verify(userService.fetchTerms()).called(2);
      verify(userService.fetchPrivacyPolicy()).called(2);
      expect(viewModel.isSuccess, isFalse);
      expect(viewModel.termsText, 'Texto nuevo.');
      expect(viewModel.termsAccepted, isFalse);
      expect(viewModel.termsError, isNotNull);
      expect(viewModel.dataConsent, isTrue);
      expect(viewModel.dataConsentError, isNull);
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
          acceptedTermsVersion: captureAnyNamed('acceptedTermsVersion'),
          acceptedPrivacyPolicyVersion: anyNamed(
            'acceptedPrivacyPolicyVersion',
          ),
        ),
      ).captured;
      expect(sentVersions, ['borrador-1', 'borrador-2']);
      expect(viewModel.isSuccess, isTrue);
    });

    test('a 409 with only a new policy unmarks only its box and keeps what '
        'was typed', () async {
      await signUpWithConflict(
        latestTerms: legalText('borrador-1'),
        latestPolicy: legalText('politica-2', text: 'Datos nuevos.'),
      );

      expect(viewModel.policyText, 'Datos nuevos.');
      expect(viewModel.dataConsent, isFalse);
      expect(viewModel.dataConsentError, isNotNull);
      expect(viewModel.termsAccepted, isTrue);
      expect(viewModel.termsError, isNull);
      expect(viewModel.errorMessage, isNull);
      expect(
        viewModel.controllerOf(RegisterField.email).text,
        'ana@correo.com',
      );
      expect(viewModel.controllerOf(RegisterField.password).text, 'Secreta123');
    });

    test('a 409 with the two texts new unmarks both boxes', () async {
      await signUpWithConflict(
        latestTerms: legalText('borrador-2'),
        latestPolicy: legalText('politica-2'),
      );

      expect(viewModel.termsAccepted, isFalse);
      expect(viewModel.termsError, isNotNull);
      expect(viewModel.dataConsent, isFalse);
      expect(viewModel.dataConsentError, isNotNull);
      expect(viewModel.errorMessage, isNull);
    });

    test('a 409 with the same two versions is told with the message of the '
        'API and keeps the acceptances', () async {
      await signUpWithConflict(
        latestTerms: legalText('borrador-1'),
        latestPolicy: legalText('politica-1'),
        message: 'El correo o la cédula ya están registrados.',
      );

      verify(userService.fetchTerms()).called(2);
      expect(
        viewModel.errorMessage,
        'El correo o la cédula ya están registrados.',
      );
      expect(viewModel.termsAccepted, isTrue);
      expect(viewModel.termsError, isNull);
      expect(viewModel.dataConsent, isTrue);
      expect(viewModel.dataConsentError, isNull);
      expect(viewModel.isSuccess, isFalse);
    });

    test('when the texts do not load after a 409, trying again still unmarks '
        'only the one that changed', () async {
      answerTermsWith([legalText('borrador-1')]);
      answerPolicyWith([
        legalText('politica-1'),
        failure('Falla de conexión.'),
        legalText('politica-2'),
      ]);
      await viewModel.loadTexts();
      fillForm();
      acceptBoth();
      when(anySignUp()).thenAnswer(
        (_) async => failure('La política cambió.', statusCode: 409),
      );
      await viewModel.performRegister();
      expect(viewModel.textsStatus, LegalTextsStatus.failed);
      expect(viewModel.canSubmit, isFalse);

      await viewModel.loadTexts();

      expect(viewModel.textsStatus, LegalTextsStatus.ready);
      expect(viewModel.termsAccepted, isTrue);
      expect(viewModel.dataConsent, isFalse);
      expect(viewModel.dataConsentError, isNotNull);
      expect(viewModel.errorMessage, isNull);
    });

    test('a 422 flags the input the API rejected until it is edited', () async {
      await loadTexts();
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
      await loadTexts();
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

    test('a 422 about the policy is told under its checkbox', () async {
      await loadTexts();
      fillForm();
      acceptBoth();
      when(anySignUp()).thenAnswer(
        (_) async => failure(
          "El campo 'política de datos' es obligatorio.",
          statusCode: 422,
          field: 'accepted_privacy_policy_version',
        ),
      );

      await viewModel.performRegister();

      expect(
        viewModel.dataConsentError,
        "El campo 'política de datos' es obligatorio.",
      );
      expect(viewModel.termsError, isNull);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.firstRejectedField, isNull);
    });

    test('a rejection that names no input goes to the notice of the form, and '
        'editing any input takes it away', () async {
      await loadTexts();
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
      'reset empties the form after a sign-up and keeps the two texts',
      () async {
        await loadTexts();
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
        expect(viewModel.textsStatus, LegalTextsStatus.ready);
        expect(viewModel.canSubmit, isTrue);
      },
    );
  });
}
