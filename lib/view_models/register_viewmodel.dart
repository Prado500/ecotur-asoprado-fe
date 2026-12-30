import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../utils/validators.dart';

/// The text inputs of the sign-up, in the order the form asks for them:
/// first who the person is, then how they will get in.
enum RegisterField {
  /// First names.
  firstName('first_name'),

  /// Last names.
  lastName('last_name'),

  /// Citizenship card number.
  cedula('cedula'),

  /// Mobile number; the only input that may stay empty.
  phone('phone'),

  /// Email address, where the activation link is sent.
  email('email'),

  /// New password.
  password('password'),

  /// Second typing of the password; it is compared here and never sent.
  confirmPassword(null);

  const RegisterField(this.apiName);

  /// Name the API gives this input when it rejects it, or null for the one
  /// input the API never sees.
  final String? apiName;
}

/// How far the two texts of the sign-up, the terms and the data policy, are
/// on their way from the API.
enum LegalTextsStatus {
  /// At least one of them is not here yet.
  loading,

  /// Both are loaded: they can be read and accepted.
  ready,

  /// At least one request failed; without both texts nobody can sign up.
  failed,
}

/// State of the sign-up form: what the tourist typed, the two texts the API
/// gave, their acceptances and what came back from the API.
///
/// It validates before it sends, and it sorts a rejection of the API into the
/// place where the person can fix it: an input, one of the two acceptances
/// or a notice next to the button.
class RegisterViewModel extends ChangeNotifier {
  /// Creates the state of a sign-up that sends through [_userService].
  RegisterViewModel(this._userService);

  static const String _termsApiName = 'accepted_terms_version';
  static const String _policyApiName = 'accepted_privacy_policy_version';
  static const int _conflictStatusCode = 409;

  final UserService _userService;

  // The ViewModel owns the controllers so the form keeps what was typed when
  // the screen swaps it for the sign-in and back.
  final Map<RegisterField, TextEditingController> _controllers = {
    for (final field in RegisterField.values) field: TextEditingController(),
  };

  final Map<RegisterField, String> _rejections = {};

  final _LegalText _terms = _LegalText();
  final _LegalText _policy = _LegalText();
  LegalTextsStatus _textsStatus = LegalTextsStatus.loading;
  bool _isFetchingTexts = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _registeredEmail;
  bool _isDisposed = false;

  /// Holds what the user types in [field].
  TextEditingController controllerOf(RegisterField field) =>
      _controllers[field]!;

  /// Whether the sign-up request is running.
  bool get isLoading => _isLoading;

  /// Where the two texts are: loading, ready or failed.
  LegalTextsStatus get textsStatus => _textsStatus;

  /// Text of the terms as the API gave it, or null while there is none. The
  /// version that comes with it is sent with the sign-up and never shown.
  String? get termsText => _terms.text;

  /// Whether the tourist accepted the terms that [termsText] shows.
  bool get termsAccepted => _terms.isAccepted;

  /// What to say under the terms checkbox, or null.
  String? get termsError => _terms.error;

  /// Text of the data policy as the API gave it, or null while there is
  /// none. Its version travels as the one of the terms does.
  String? get policyText => _policy.text;

  /// Whether the tourist accepted the policy that [policyText] shows and,
  /// with it, the handling of their personal data.
  bool get dataConsent => _policy.isAccepted;

  /// What to say under the personal data checkbox, or null.
  String? get dataConsentError => _policy.error;

  /// A rejection that belongs to no input, for the notice next to the
  /// button; null when there is none.
  String? get errorMessage => _errorMessage;

  /// Address the activation link was sent to; null until a sign-up succeeds.
  String? get registeredEmail => _registeredEmail;

  /// Whether the last sign-up created the account.
  bool get isSuccess => _registeredEmail != null;

  /// Whether a sign-up can be sent: both texts are loaded, so there are two
  /// versions to accept, and no request is running.
  bool get canSubmit => _textsStatus == LegalTextsStatus.ready && !_isLoading;

  /// The message for what [field] holds now, or null if it is valid.
  String? validate(RegisterField field) {
    final value = controllerOf(field).text;
    return switch (field) {
      RegisterField.firstName => Validators.firstName(value),
      RegisterField.lastName => Validators.lastName(value),
      RegisterField.cedula => Validators.cedula(value),
      RegisterField.phone => Validators.optionalPhone(value),
      RegisterField.email => Validators.email(value),
      RegisterField.password => Validators.newPassword(value),
      RegisterField.confirmPassword => Validators.passwordConfirmation(
        value,
        controllerOf(RegisterField.password).text,
      ),
    };
  }

  /// First input, in the order of the form, whose value is not valid; null
  /// when all of them are.
  RegisterField? get firstInvalidField => RegisterField.values
      .where((field) => validate(field) != null)
      .firstOrNull;

  /// What the API said about [field] when it rejected the last sign-up, or
  /// null.
  String? rejectionOf(RegisterField field) => _rejections[field];

  /// First input, in the order of the form, that the API rejected; null when
  /// it rejected none.
  RegisterField? get firstRejectedField =>
      RegisterField.values.where(_rejections.containsKey).firstOrNull;

  /// Tells the state that the user changed [field]: what the API said about
  /// the previous attempt no longer describes what is typed.
  void onFieldEdited(RegisterField field) {
    final hadRejection = _rejections.remove(field) != null;
    if (!hadRejection && _errorMessage == null) return;
    _errorMessage = null;
    _notify();
  }

  /// Marks or unmarks the acceptance of the terms. It does nothing while
  /// one of the two texts is missing.
  void setTermsAccepted(bool value) => _setAccepted(_terms, value);

  /// Marks or unmarks the acceptance of the data policy. It does nothing
  /// while one of the two texts is missing.
  void setDataConsent(bool value) => _setAccepted(_policy, value);

  /// Asks the API for the two texts, unless they are already here or on
  /// their way. The screen calls it when the sign-up opens and when the user
  /// retries after a failure.
  Future<void> loadTexts() async {
    if (_isFetchingTexts || _textsStatus == LegalTextsStatus.ready) return;
    await _fetchTexts();
  }

  /// Sends the sign-up if every input is valid and both acceptances are
  /// marked; otherwise it says what is missing and calls nothing.
  ///
  /// The versions sent are the ones of the texts that were shown. If the API
  /// answers that one is no longer the current one, both are loaded again
  /// and the one that changed must be accepted again: no account was created.
  Future<void> performRegister() async {
    final termsVersion = _terms.version;
    final policyVersion = _policy.version;
    if (!canSubmit || termsVersion == null || policyVersion == null) return;

    _errorMessage = null;
    _rejections.clear();
    _terms.error = _terms.isAccepted
        ? null
        : 'Acepta los términos y condiciones para crear tu cuenta.';
    _policy.error = _policy.isAccepted
        ? null
        : 'Autoriza el tratamiento de tus datos personales para crear tu '
              'cuenta.';

    if (firstInvalidField != null ||
        !_terms.isAccepted ||
        !_policy.isAccepted) {
      _notify();
      return;
    }

    _isLoading = true;
    _notify();

    final email = _trimmed(RegisterField.email);
    final phone = _trimmed(RegisterField.phone);

    final result = await _userService.registerTourist(
      cedula: _trimmed(RegisterField.cedula),
      email: email,
      password: _trimmed(RegisterField.password),
      firstName: _trimmed(RegisterField.firstName),
      lastName: _trimmed(RegisterField.lastName),
      // The API takes no phone or a valid one, never an empty text.
      phone: phone.isEmpty ? null : phone,
      acceptedTermsVersion: termsVersion,
      acceptedPrivacyPolicyVersion: policyVersion,
    );

    if (result['success'] == true) {
      _registeredEmail = email;
    } else {
      await _sortRejection(result);
    }

    _isLoading = false;
    _notify();
  }

  /// Empties the form after a sign-up so another one can start. The two
  /// texts stay loaded: they did not change because someone signed up.
  void reset() {
    for (final controller in _controllers.values) {
      controller.clear();
    }
    _rejections.clear();
    for (final text in [_terms, _policy]) {
      text.isAccepted = false;
      text.error = null;
    }
    _errorMessage = null;
    _registeredEmail = null;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _setAccepted(_LegalText text, bool value) {
    if (_textsStatus != LegalTextsStatus.ready) return;
    text.isAccepted = value;
    if (value) text.error = null;
    _notify();
  }

  /// Asks for the two texts at once and says whether one of them is not the
  /// one the person had read, which then has to be accepted again.
  ///
  /// When a request fails, what was loaded before is kept: once a retry
  /// brings both, only a text that did change loses its acceptance.
  Future<bool> _fetchTexts() async {
    _isFetchingTexts = true;
    _textsStatus = LegalTextsStatus.loading;
    _notify();

    final (termsResult, policyResult) = await (
      _userService.fetchTerms(),
      _userService.fetchPrivacyPolicy(),
    ).wait;
    _isFetchingTexts = false;

    final newTerms = _readText(termsResult);
    final newPolicy = _readText(policyResult);
    if (newTerms == null || newPolicy == null) {
      _textsStatus = LegalTextsStatus.failed;
      _notify();
      return false;
    }

    final termsChanged = _terms.replaceWith(
      newTerms,
      changedMessage:
          'Los términos y condiciones cambiaron. Léelos y acéptalos de '
          'nuevo para crear tu cuenta.',
    );
    final policyChanged = _policy.replaceWith(
      newPolicy,
      changedMessage:
          'La política de privacidad cambió. Léela y acéptala de nuevo para '
          'crear tu cuenta.',
    );
    final hasChanges = termsChanged || policyChanged;
    // What is under the checkbox already explains the last rejection.
    if (hasChanges) _errorMessage = null;
    _textsStatus = LegalTextsStatus.ready;
    _notify();
    return hasChanges;
  }

  /// The version and the text of an answer, or null when the request failed
  /// or either of them did not come.
  ({String version, String text})? _readText(Map<String, dynamic> result) =>
      switch (result) {
        {
          'success': true,
          'data': {'version': final String version, 'text': final String text},
        }
            when version.isNotEmpty && text.isNotEmpty =>
          (version: version, text: text),
        _ => null,
      };

  /// Puts what the API answered where the person can act on it.
  Future<void> _sortRejection(Map<String, dynamic> result) async {
    final message =
        result['message']?.toString() ??
        'No pudimos crear tu cuenta. Inténtalo de nuevo.';

    // A conflict may be a text that changed, and then its checkbox says so.
    // With the same two versions it is another one (an e-mail that is
    // already registered) and it is told like any other rejection.
    if (result['statusCode'] == _conflictStatusCode && await _fetchTexts()) {
      return;
    }

    final rawField = result['field'];
    final field = RegisterField.values
        .where((field) => rawField != null && field.apiName == rawField)
        .firstOrNull;

    if (field != null) {
      _rejections[field] = message;
    } else if (rawField == _termsApiName) {
      _terms.error = message;
    } else if (rawField == _policyApiName) {
      _policy.error = message;
    } else {
      _errorMessage = message;
    }
  }

  String _trimmed(RegisterField field) => controllerOf(field).text.trim();

  // A request may end after the screen is gone (the user signed in
  // meanwhile); there is nobody left to tell.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }
}

/// One of the two texts a sign-up accepts: what the API gave and what the
/// person did with it.
class _LegalText {
  String? version;
  String? text;
  bool isAccepted = false;

  /// What to say under its checkbox, or null.
  String? error;

  /// Takes the text that has just arrived and says whether it is not the one
  /// that was here. An acceptance belongs to the text that was read: a new
  /// version has to be accepted again, and [changedMessage] says it.
  bool replaceWith(
    ({String version, String text}) latest, {
    required String changedMessage,
  }) {
    final hasChanged = version != null && version != latest.version;
    if (hasChanged) {
      isAccepted = false;
      error = changedMessage;
    }
    version = latest.version;
    text = latest.text;
    return hasChanged;
  }
}
