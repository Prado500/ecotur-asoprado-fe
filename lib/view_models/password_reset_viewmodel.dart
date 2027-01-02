import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../utils/validators.dart';

/// State of what recovering a password takes: asking for the link and, with
/// the token it carries, setting another password (ADR-0014).
///
/// The page that asks for the link uses only the first. The page the link
/// opens uses both: when the API rejects its link, it asks for another one.
///
/// It does not navigate. What the person reads after each request is what
/// the API answered: the client does not know whether an address has an
/// account, nor whether an e-mail went out.
class PasswordResetViewModel extends ChangeNotifier {
  /// Creates the ViewModel over the service that sends both requests, the
  /// session to close once the password changes and the [token] the link
  /// carried.
  PasswordResetViewModel(
    this._authService,
    this._sessionService, {
    this.token = '',
  });

  /// What the person reads when the API changes the password and writes no
  /// message.
  static const String _changedWithoutMessage = 'Tu contraseña cambió.';

  /// What the person reads when the API takes the request for a link and
  /// writes no message.
  static const String _requestedWithoutMessage = 'Recibimos tu solicitud.';

  /// What the person reads when a request fails without a message.
  static const String _failedWithoutMessage =
      'Algo salió mal. Inténtalo de nuevo.';

  /// The status code of a link that ran out, was used or is not one.
  static const int _rejectedLinkCode = 400;

  /// The names the API gives the two values it may reject.
  static const String _tokenApiName = 'token';
  static const String _passwordApiName = 'new_password';

  final AuthService _authService;
  final SessionService _sessionService;

  /// The token the link of the e-mail carried; empty where there is none.
  final String token;

  bool _isRequesting = false;
  String? _requestMessage;
  String? _requestError;
  bool _isChanging = false;
  String? _changedMessage;
  String? _changeError;
  bool _isLinkRejected = false;
  ({String password, String message})? _rejection;
  bool _isDisposed = false;

  /// Whether a link is being asked for.
  bool get isRequesting => _isRequesting;

  /// What the API answered to the request for a link, or `null`.
  String? get requestMessage => _requestMessage;

  /// Why a link could not be asked for, or `null`.
  String? get requestError => _requestError;

  /// Whether the new password is being sent.
  bool get isChanging => _isChanging;

  /// What the API answered when it changed the password, or `null` while it
  /// has not.
  String? get changedMessage => _changedMessage;

  /// Whether the API changed the password.
  bool get isChanged => _changedMessage != null;

  /// Why the password was not changed, or `null`. What is wrong with the
  /// password itself is in [validatePassword].
  String? get changeError => _changeError;

  /// Whether the API rejected the link, so another one has to be asked for.
  /// Without an answer, or when the server failed, the link may still be
  /// good and what is left is to try again.
  bool get isLinkRejected => _isLinkRejected;

  /// The message for [value] as the new password, or `null` when it can be
  /// sent. Besides the rules of the sign-up, it remembers the password the
  /// API rejected and why: sending the same one again would change nothing.
  String? validatePassword(String? value) {
    final rejection = _rejection;
    return rejection != null && value?.trim() == rejection.password
        ? rejection.message
        : Validators.newPassword(value);
  }

  /// Asks for a link that sets another password for the account of [email]
  /// and keeps what the API answers. An address that is not one is not sent.
  Future<void> requestLink(String email) async {
    if (_isRequesting) return;
    _requestMessage = null;
    _requestError = Validators.email(email);
    if (_requestError != null) {
      _notify();
      return;
    }

    _isRequesting = true;
    _notify();

    final result = await _authService.requestPasswordReset(email.trim());

    _isRequesting = false;
    if (result['success'] == true) {
      _requestMessage = _messageIn(result['data'], _requestedWithoutMessage);
    } else {
      _requestError = result['message']?.toString() ?? _failedWithoutMessage;
    }
    _notify();
  }

  /// Sends the new [password], without the spaces around it, if it passes its
  /// rules and [confirmation] is the same one. It is also how a request that
  /// got no answer is tried again.
  ///
  /// Once the API changes it, the session of this device is closed, whoever
  /// it belongs to: the API has just ended the ones of the account.
  Future<void> changePassword({
    required String password,
    required String confirmation,
  }) async {
    if (_isChanging ||
        validatePassword(password) != null ||
        Validators.passwordConfirmation(confirmation, password) != null) {
      return;
    }
    _isChanging = true;
    _changeError = null;
    _notify();

    // The API takes the spaces off at the sign-up, and the sign-in does too:
    // one that was kept here would leave the person out (ADR-0014).
    final newPassword = password.trim();
    final result = await _authService.resetPassword(
      token: token,
      newPassword: newPassword,
    );

    if (result['success'] == true) {
      await _sessionService.destroySession();
      _changedMessage = _messageIn(result['data'], _changedWithoutMessage);
    } else {
      _sortRejection(result, newPassword);
    }
    _isChanging = false;
    _notify();
  }

  /// Keeps what the API answered when it did not change the password: with
  /// the password, with the link or as the reason of a failure.
  void _sortRejection(Map<String, dynamic> result, String password) {
    final message = result['message']?.toString() ?? _failedWithoutMessage;
    final field = result['field'];
    if (field == _passwordApiName) {
      _rejection = (password: password, message: message);
      return;
    }
    _changeError = message;
    _isLinkRejected =
        result['statusCode'] == _rejectedLinkCode || field == _tokenApiName;
  }

  /// The `message` the API wrote in [data], or [fallback] when it wrote
  /// none.
  static String _messageIn(Object? data, String fallback) {
    final message = data is Map ? data['message'] : null;
    return message is String && message.trim().isNotEmpty ? message : fallback;
  }

  /// Tells the listeners, unless the screen is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
