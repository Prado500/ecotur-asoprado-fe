import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages the application's global session state (App-Wide State).
/// It strictly handles token persistence, role decoding, and state broadcasting,
/// remaining completely agnostic to network operations.
///
/// No other class reads or writes the token: the HTTP client asks this
/// service for it on every request (ADR-0004).
class SessionService extends ChangeNotifier {
  /// The only session of the running application.
  ///
  /// Every class that needs the session takes it through its constructor and
  /// falls back to this one, so a screen, a ViewModel and the HTTP client all
  /// see the same state, and a test can still hand in its own.
  static final SessionService shared = SessionService();

  static const String _tokenKey = 'jwt_token';

  bool _isAuthenticated = false;
  String _userRole = 'tourist';
  bool _sessionExpired = false;

  bool get isAuthenticated => _isAuthenticated;
  String get userRole => _userRole;

  /// Whether the session was closed because the API answered 401 to a request
  /// that carried the token, and nobody has told the person yet.
  ///
  /// The client cannot tell why the API rejected the token (it ran out, the
  /// account was deactivated, the email changed): the mark only says that the
  /// session ended without the person asking for it.
  bool get sessionExpired => _sessionExpired;

  /// Establishes an active session in local storage and memory after a successful login.
  ///
  /// It also lowers [sessionExpired]: a new session leaves nothing to tell
  /// about the one that ended.
  Future<void> establishSession(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);

    _userRole = _getRoleFromToken(token);
    _isAuthenticated = true;
    _sessionExpired = false;
    notifyListeners(); // Broadcasts the login event globally
  }

  /// Destroys the current session and purges the token from the device.
  Future<void> destroySession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);

    _isAuthenticated = false;
    _userRole = 'tourist';
    notifyListeners(); // Broadcasts the logout event globally
  }

  /// Verifies if a valid session token currently exists in local storage.
  Future<bool> checkExistingSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_tokenKey)) {
      final token = prefs.getString(_tokenKey)!;
      _userRole = _getRoleFromToken(token);
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// The stored token, or `null` when nobody is signed in.
  ///
  /// It exists for the HTTP client, which sends it with every request.
  Future<String?> readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Closes a session the API no longer accepts.
  ///
  /// It removes the token, leaves the session closed and raises
  /// [sessionExpired], so whoever listens can take the person back to the
  /// entry and say why. Signing out on purpose is [destroySession], which
  /// raises no mark.
  Future<void> expire() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);

    _isAuthenticated = false;
    _userRole = 'tourist';
    _sessionExpired = true;
    notifyListeners();
  }

  /// Lowers [sessionExpired] once the person has been told, so the notice is
  /// not shown twice.
  void acknowledgeExpiry() {
    if (!_sessionExpired) return;
    _sessionExpired = false;
    notifyListeners();
  }

  /// Decodes the JWT payload to extract the user's role without external dependencies.
  String _getRoleFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return 'tourist';

      String payload = parts[1];
      String normalized = base64Url.normalize(payload);
      String decoded = utf8.decode(base64Url.decode(normalized));

      final data = json.decode(decoded);
      return data['role'] ?? 'tourist';
    } catch (e) {
      return 'tourist';
    }
  }
}
