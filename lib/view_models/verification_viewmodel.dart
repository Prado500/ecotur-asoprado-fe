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

  /// The first status code that means the request itself was refused.
  static const int _firstRejectionCode = 400;

  /// The first status code that means the server failed.
  static const int _firstServerErrorCode = 500;

  final AuthService _authService;

  /// The token the link of the e-mail carried; empty where there is none.
  final String token;

  bool _isLoading = false;
  String? _verifiedMessage;
  String? _errorMessage;
  bool _isLinkRejected = false;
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

  /// Whether the page offers to ask for another link, instead of sending the
  /// token again: only once the API rejected the token. Without an answer, or
  /// when the server failed, the link may still be good and what is left is
  /// to try again.
  bool get offersResend => _isLinkRejected;

  /// Whether another link is being asked for.
  bool get isResending => _isResending;

  /// What the API answered to the request for another link, or `null`.
  String? get resendMessage => _resendMessage;

  /// Why another link could not be asked for, or `null`.
  String? get resendError => _resendError;

  /// Sends the token and keeps what the API answers. It is also how a request
  /// that got no answer is tried again.
  Future<void> performVerification() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _isLinkRejected = false;
    _notify();

    final result = await _authService.verifyEmail(token);

    _isLoading = false;
    if (result['success'] == true) {
      _verifiedMessage = _messageIn(result['data'], _verifiedWithoutMessage);
    } else {
      _errorMessage = result['message']?.toString() ?? _failedWithoutMessage;
      _isLinkRejected = _isRejection(result['statusCode']);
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

  /// Whether [statusCode] is one the API refuses a request with, a 4xx. A
  /// request that got no answer has none.
  static bool _isRejection(Object? statusCode) =>
      statusCode is int &&
      statusCode >= _firstRejectionCode &&
      statusCode < _firstServerErrorCode;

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
