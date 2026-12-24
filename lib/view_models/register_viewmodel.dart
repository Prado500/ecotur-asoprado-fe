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

/// How far the terms and conditions are on their way from the API.
enum TermsStatus {
  /// Not here yet.
  loading,

  /// Loaded: they can be read and accepted.
  ready,

  /// The request failed; without them nobody can sign up.
  failed,
}

/// State of the sign-up form: what the tourist typed, the terms the API
/// gave, the two acceptances and what came back from the API.
///
/// It validates before it sends, and it sorts a rejection of the API into the
/// place where the person can fix it: an input, one of the two acceptances
/// or a notice next to the button.
class RegisterViewModel extends ChangeNotifier {
  /// Creates the state of a sign-up that sends through [_userService].
  RegisterViewModel(this._userService);

  static const String _termsApiName = 'accepted_terms_version';
  static const String _dataConsentApiName = 'data_consent';
  static const int _conflictStatusCode = 409;

  final UserService _userService;

  // The ViewModel owns the controllers so the form keeps what was typed when
  // the screen swaps it for the sign-in and back.
  final Map<RegisterField, TextEditingController> _controllers = {
    for (final field in RegisterField.values) field: TextEditingController(),
  };

  final Map<RegisterField, String> _rejections = {};

  TermsStatus _termsStatus = TermsStatus.loading;
  bool _isFetchingTerms = false;
  String? _termsVersion;
  String? _termsText;
  bool _termsAccepted = false;
  String? _termsError;
  bool _dataConsent = false;
  String? _dataConsentError;
  bool _isLoading = false;
  String? _errorMessage;
  String? _registeredEmail;
  bool _isDisposed = false;

  /// Holds what the user types in [field].
  TextEditingController controllerOf(RegisterField field) =>
      _controllers[field]!;

  /// Whether the sign-up request is running.
  bool get isLoading => _isLoading;

  /// Where the terms and conditions are: loading, ready or failed.
  TermsStatus get termsStatus => _termsStatus;

  /// Text of the terms as the API gave it, or null while there is none. The
  /// version that comes with it is sent with the sign-up and never shown.
  String? get termsText => _termsText;

  /// Whether the tourist accepted the terms that [termsText] shows.
  bool get termsAccepted => _termsAccepted;

  /// What to say under the terms checkbox, or null.
  String? get termsError => _termsError;

  /// Whether the tourist authorized the handling of their personal data.
  bool get dataConsent => _dataConsent;

  /// What to say under the personal data checkbox, or null.
  String? get dataConsentError => _dataConsentError;

  /// A rejection that belongs to no input, for the notice next to the
  /// button; null when there is none.
  String? get errorMessage => _errorMessage;

  /// Address the activation link was sent to; null until a sign-up succeeds.
  String? get registeredEmail => _registeredEmail;

  /// Whether the last sign-up created the account.
  bool get isSuccess => _registeredEmail != null;

  /// Whether a sign-up can be sent: the terms are loaded, so there is a
  /// version to accept, and no request is running.
  bool get canSubmit => _termsStatus == TermsStatus.ready && !_isLoading;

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
  /// there are no terms to accept.
  void setTermsAccepted(bool value) {
    if (_termsStatus != TermsStatus.ready) return;
    _termsAccepted = value;
    if (value) _termsError = null;
    _notify();
  }

  /// Marks or unmarks the authorization to handle personal data.
  void setDataConsent(bool value) {
    _dataConsent = value;
    if (value) _dataConsentError = null;
    _notify();
  }

  /// Asks the API for the terms, unless they are already here or on their
  /// way. The screen calls it when the sign-up opens and when the user
  /// retries after a failure.
  Future<void> loadTerms() async {
    if (_isFetchingTerms || _termsStatus == TermsStatus.ready) return;
    await _fetchTerms();
  }

  /// Sends the sign-up if every input is valid and both acceptances are
  /// marked; otherwise it says what is missing and calls nothing.
  ///
  /// The version sent is the one of the terms that were shown. If the API
  /// answers that it is no longer the current one, the terms are loaded
  /// again and must be accepted again: no account was created.
  Future<void> performRegister() async {
    final termsVersion = _termsVersion;
    if (_isLoading || termsVersion == null) return;

    _errorMessage = null;
    _rejections.clear();
    _termsError = _termsAccepted
        ? null
        : 'Acepta los términos y condiciones para crear tu cuenta.';
    _dataConsentError = _dataConsent
        ? null
        : 'Autoriza el tratamiento de tus datos personales para crear tu '
              'cuenta.';

    if (firstInvalidField != null || !_termsAccepted || !_dataConsent) {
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
      dataConsent: _dataConsent,
      acceptedTermsVersion: termsVersion,
    );

    if (result['success'] == true) {
      _registeredEmail = email;
    } else {
      await _sortRejection(result, sentVersion: termsVersion);
    }

    _isLoading = false;
    _notify();
  }

  /// Empties the form after a sign-up so another one can start. The terms
  /// stay loaded: they did not change because someone signed up.
  void reset() {
    for (final controller in _controllers.values) {
      controller.clear();
    }
    _rejections.clear();
    _termsAccepted = false;
    _termsError = null;
    _dataConsent = false;
    _dataConsentError = null;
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

  Future<void> _fetchTerms() async {
    _isFetchingTerms = true;
    _termsStatus = TermsStatus.loading;
    _notify();

    final result = await _userService.fetchTerms();
    _isFetchingTerms = false;

    if (result case {
      'success': true,
      'data': {'version': final String version, 'text': final String text},
    } when version.isNotEmpty && text.isNotEmpty) {
      // An acceptance belongs to the text that was read: a new version has
      // to be accepted again.
      if (version != _termsVersion) _termsAccepted = false;
      _termsVersion = version;
      _termsText = text;
      _termsStatus = TermsStatus.ready;
    } else {
      _termsVersion = null;
      _termsText = null;
      _termsAccepted = false;
      _termsStatus = TermsStatus.failed;
    }
    _notify();
  }

  /// Puts what the API answered where the person can act on it.
  Future<void> _sortRejection(
    Map<String, dynamic> result, {
    required String sentVersion,
  }) async {
    final message =
        result['message']?.toString() ??
        'No pudimos crear tu cuenta. Inténtalo de nuevo.';

    if (result['statusCode'] == _conflictStatusCode) {
      await _fetchTerms();
      if (_termsStatus == TermsStatus.ready && _termsVersion != sentVersion) {
        _termsError =
            'Los términos y condiciones cambiaron. Léelos y acéptalos de '
            'nuevo para crear tu cuenta.';
        return;
      }
      // Same version: the conflict is another one (two sign-ups at once) and
      // it is told like any other rejection.
    }

    final rawField = result['field'];
    final field = RegisterField.values
        .where((field) => rawField != null && field.apiName == rawField)
        .firstOrNull;

    if (field != null) {
      _rejections[field] = message;
    } else if (rawField == _termsApiName) {
      _termsError = message;
    } else if (rawField == _dataConsentApiName) {
      _dataConsentError = message;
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
