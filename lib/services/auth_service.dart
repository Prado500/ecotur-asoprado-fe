import 'package:flutter/foundation.dart';
import '../abstractions/api_client.dart';

/// Stateless Domain Service handling Authentication networking.
/// It strictly executes transactional backend requests, delegating global state
/// management to the [SessionService].
class AuthService {
  final ApiClient _apiClient = ApiClient();

  /// Executes the login network request against the backend infrastructure.
  /// Returns the raw API response mapped to a unified dictionary contract.
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      return await _apiClient.post('/usuarios/login', {
        'email': email.trim(),
        'password': password,
      });
    } catch (e) {
      debugPrint('CRITICAL ERROR IN AUTH SERVICE (login): $e');
      return {
        'success': false,
        'message': 'No pudimos iniciar sesión. Inténtalo de nuevo.',
      };
    }
  }

  /// Executes the email verification network request using the provided JWT token.
  Future<Map<String, dynamic>> verifyEmail(String token) async {
    try {
      return await _apiClient.get('/usuarios/verificar-email?token=$token');
    } catch (e) {
      debugPrint('CRITICAL ERROR IN AUTH SERVICE (verifyEmail): $e');
      return {
        'success': false,
        'message': 'No pudimos verificar tu correo. Inténtalo de nuevo.',
      };
    }
  }

  /// Asks the API for another verification e-mail for [email].
  ///
  /// The API answers the same to every address that is one, whether an
  /// account waits for it or not, so the answer says nothing about who has
  /// an account. An address that is not one is rejected.
  Future<Map<String, dynamic>> resendVerification(String email) async {
    try {
      return await _apiClient.post('/usuarios/reenviar-verificacion', {
        'email': email.trim(),
      });
    } catch (e) {
      debugPrint('CRITICAL ERROR IN AUTH SERVICE (resendVerification): $e');
      return {
        'success': false,
        'message': 'No pudimos pedir otro enlace. Inténtalo de nuevo.',
      };
    }
  }

  /// Asks the API for a link that sets another password for the account of
  /// [email].
  ///
  /// The API answers the same to every address that is one, whether it has
  /// an account or not, and also when it sends no second e-mail because the
  /// first is less than a minute old.
  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    try {
      return await _apiClient.post('/usuarios/recuperar-contrasena', {
        'email': email.trim(),
      });
    } catch (e) {
      debugPrint('CRITICAL ERROR IN AUTH SERVICE (requestPasswordReset): $e');
      return {
        'success': false,
        'message': 'No pudimos pedir el enlace. Inténtalo de nuevo.',
      };
    }
  }

  /// Sets [newPassword], as it is given, on the account the [token] of a
  /// link belongs to. The answer carries no session: the person signs in
  /// afterwards.
  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      return await _apiClient.post('/usuarios/restablecer-contrasena', {
        'token': token,
        'new_password': newPassword,
      });
    } catch (e) {
      debugPrint('CRITICAL ERROR IN AUTH SERVICE (resetPassword): $e');
      return {
        'success': false,
        'message': 'No pudimos cambiar tu contraseña. Inténtalo de nuevo.',
      };
    }
  }
}
