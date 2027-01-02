import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';

/// State of the sign-in: what the person typed, whether it is being sent
/// and what went wrong the last time.
///
/// It sends the sign-in through [AuthService] and, when the API accepts it,
/// hands the token to [SessionService], the only one that keeps it. It does
/// not navigate: it gives back the role, and the screen decides where to go.
class LoginViewModel extends ChangeNotifier {
  /// Creates the ViewModel over the service that signs in and the session
  /// that keeps the token.
  LoginViewModel(this._authService, this._sessionService);

  /// What the person reads when the answer cannot be used and the API gave
  /// no message of its own.
  static const String _unusableAnswer =
      'No pudimos iniciar sesión. Inténtalo de nuevo.';

  static final RegExp _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  final AuthService _authService;
  final SessionService _sessionService;

  /// Holds the e-mail address the person types.
  final TextEditingController emailController = TextEditingController();

  /// Holds the password the person types.
  final TextEditingController passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  /// Whether the sign-in is being sent.
  bool get isLoading => _isLoading;

  /// Why the last sign-in did not work, or `null`. It stays until the next
  /// one is sent, so the screen can paint it next to the form.
  String? get errorMessage => _errorMessage;

  /// Sends the sign-in and, if the API accepts it, opens the session.
  ///
  /// Gives back the role of whoever signed in, or `null` when nobody did:
  /// something is missing, the API rejected it, its answer carries no token
  /// or the sign-in was closed before the answer arrived. In the first three
  /// cases [errorMessage] says why.
  Future<String?> performLogin() async {
    final email = emailController.text.trim();
    // The spaces around a password do not count: the API takes them off at
    // the sign-up, and the client does when it is recovered. Sending them
    // here would leave out whoever types them every time (ADR-0014).
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _fail('Escribe tu correo y tu contraseña.');
      return null;
    }
    if (!_emailRegex.hasMatch(email)) {
      _fail('Escribe un correo válido.');
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    _notify();

    final result = await _authService.login(email, password);
    // Closing the sign-in is not signing in: an answer that arrives after
    // it opens no session.
    if (_isDisposed) return null;

    final data = result['data'];
    final token = data is Map ? data['access_token'] : null;

    if (result['success'] != true) {
      _fail(result['message']?.toString() ?? _unusableAnswer);
      return null;
    }
    if (token is! String || token.isEmpty) {
      _fail(_unusableAnswer);
      return null;
    }

    await _sessionService.establishSession(token);
    _isLoading = false;
    _notify();
    return _sessionService.userRole;
  }

  /// Leaves [message] as the reason nobody signed in, and stops loading.
  void _fail(String message) {
    _isLoading = false;
    _errorMessage = message;
    _notify();
  }

  /// Tells the listeners, unless the screen is already closed: an answer may
  /// arrive after it.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
