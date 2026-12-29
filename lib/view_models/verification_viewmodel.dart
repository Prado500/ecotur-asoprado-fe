import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';

/// State of what confirming an e-mail address takes: sending the token of
/// the link and asking for another link.
///
/// The page the link opens uses both. The sign-in uses only the second, for
/// an account that is still waiting for its e-mail, so it hands over no
/// token.
///
/// What the person reads after each request is what the API answered: the
/// client does not know what a verified address lets the person do, nor
/// whether another e-mail was sent.
class VerificationViewModel extends ChangeNotifier {
  /// Creates the ViewModel over the service that verifies and the [token]
  /// the link carried.
  VerificationViewModel(this._authService, {this.token = ''});

  /// What the person reads when the API confirms and writes no message.
  static const String _verifiedWithoutMessage =
      'El servidor confirmó la verificación.';

  /// What the person reads when the API takes the request for another link
  /// and writes no message.
  static const String _resentWithoutMessage = 'Recibimos tu solicitud.';

  /// What the person reads when a request fails without a message.
  static const String _failedWithoutMessage =
      'Algo salió mal. Inténtalo de nuevo.';

  final AuthService _authService;

  /// The token the link of the e-mail carried; empty where there is none.
  final String token;

  bool _isLoading = false;
  String? _verifiedMessage;
  String? _errorMessage;
  bool _isResending = false;
  String? _resendMessage;
  String? _resendError;
  bool _isDisposed = false;

  /// Whether the token is being sent.
  bool get isLoading => _isLoading;

  /// What the API answered when it accepted the token, or `null` while it
  /// has not.
  String? get verifiedMessage => _verifiedMessage;

  /// Whether the API accepted the token.
  bool get isVerified => _verifiedMessage != null;

  /// Why the token was not accepted, or `null`.
  String? get errorMessage => _errorMessage;

  /// Whether the page offers to ask for another link: once the token was
  /// not accepted. A link that ran out is the usual reason.
  bool get offersResend => _errorMessage != null;

  /// Whether another link is being asked for.
  bool get isResending => _isResending;

  /// What the API answered to the request for another link, or `null`.
  String? get resendMessage => _resendMessage;

  /// Why another link could not be asked for, or `null`.
  String? get resendError => _resendError;

  /// Sends the token and keeps what the API answers.
  Future<void> performVerification() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();

    final result = await _authService.verifyEmail(token);

    _isLoading = false;
    if (result['success'] == true) {
      _verifiedMessage = _messageIn(result['data'], _verifiedWithoutMessage);
    } else {
      _errorMessage = result['message']?.toString() ?? _failedWithoutMessage;
    }
    _notify();
  }

  /// Asks for another verification e-mail for [email] and keeps what the
  /// API answers. An address that is not one is not sent.
  Future<void> resendVerification(String email) async {
    if (_isResending) return;
    _resendMessage = null;
    _resendError = Validators.email(email);
    if (_resendError != null) {
      _notify();
      return;
    }

    _isResending = true;
    _notify();

    final result = await _authService.resendVerification(email.trim());

    _isResending = false;
    if (result['success'] == true) {
      _resendMessage = _messageIn(result['data'], _resentWithoutMessage);
    } else {
      _resendError = result['message']?.toString() ?? _failedWithoutMessage;
    }
    _notify();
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
