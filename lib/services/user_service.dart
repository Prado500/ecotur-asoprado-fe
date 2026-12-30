import 'package:flutter/foundation.dart';
import '../abstractions/api_client.dart';
import '../models/user_model.dart';

/// Stateless Domain Service handling User and Tourist-related networking operations.
///
/// It acts as the networking intermediary between the ViewModels and the [ApiClient],
/// strictly mapping DTOs and handling raw HTTP responses.
class UserService {
  final ApiClient _apiClient = ApiClient();

  /// Asks for the terms and conditions a tourist accepts when signing up.
  ///
  /// The route is public. A successful result carries, under `data`, the
  /// `version` of the terms and their plain `text`.
  Future<Map<String, dynamic>> fetchTerms() async {
    return _apiClient.get('/usuarios/terminos');
  }

  /// Asks for the policy on the handling of personal data a tourist accepts
  /// when signing up.
  ///
  /// The route is public and answers as the one of [fetchTerms]: the
  /// `version` of the policy and its plain `text`.
  Future<Map<String, dynamic>> fetchPrivacyPolicy() async {
    return _apiClient.get('/usuarios/politica-de-datos');
  }

  /// Registers a new tourist by dispatching the payload to the backend.
  ///
  /// [phone] is optional in the API, which takes none or a valid one: an
  /// empty one is left out of the payload. [acceptedTermsVersion] and
  /// [acceptedPrivacyPolicyVersion] are the versions of the two texts the
  /// tourist was shown and accepted; the API rejects a sign-up without
  /// either of them, or with one that is no longer the current one.
  ///
  /// Returns a standardized map containing the operation's success status and
  /// message; a rejection also carries its `statusCode` and, when the API
  /// names the input it rejected, its `field`.
  Future<Map<String, dynamic>> registerTourist({
    required String cedula,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
    required String acceptedTermsVersion,
    required String acceptedPrivacyPolicyVersion,
  }) async {
    try {
      return await _apiClient.post('/usuarios/registro', {
        'cedula': cedula,
        'email': email,
        'password': password,
        'first_name': firstName,
        'last_name': lastName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'accepted_terms_version': acceptedTermsVersion,
        'accepted_privacy_policy_version': acceptedPrivacyPolicyVersion,
      });
    } catch (e) {
      debugPrint('CRITICAL ERROR IN TOURIST SERVICE (registerTourist): $e');
      return {
        'success': false,
        'message': 'No pudimos crear tu cuenta. Inténtalo de nuevo.',
      };
    }
  }

  /// Fetches the generic profile data of the currently authenticated user.
  ///
  /// Consumes the protected GET `/usuarios/mi-perfil` endpoint.
  Future<Map<String, dynamic>> fetchMyProfile() async {
    try {
      return await _apiClient.get('/usuarios/mi-perfil');
    } catch (e) {
      debugPrint('CRITICAL ERROR IN TOURIST SERVICE (fetchMyProfile): $e');
      return {'success': false, 'message': 'No pudimos cargar tu perfil.'};
    }
  }

  /// Retrieves the complete directory of active and inactive users.
  ///
  /// Consumes the protected GET `/usuarios/` endpoint. The backend automatically
  /// enforces hierarchical visibility rules (e.g., obscuring superadmins).
  Future<List<UserModel>> fetchUsers() async {
    try {
      final response = await _apiClient.get('/usuarios/');
      if (response['success']) {
        final List<dynamic> data = response['data'] ?? [];
        return data.map((json) => UserModel.fromJson(json)).toList();
      }
      throw Exception(response['message']);
    } catch (e) {
      debugPrint('Error in TouristService (fetchUsers): $e');
      throw Exception('No pudimos cargar los usuarios.');
    }
  }

  /// Retrieves the collection of logically deleted users.
  ///
  /// Consumes the administrative GET `/usuarios/admin/eliminados` endpoint
  /// to populate the recycle bin Kanban column.
  Future<List<UserModel>> fetchDeletedUsers() async {
    try {
      final response = await _apiClient.get('/usuarios/admin/eliminados');
      if (response['success']) {
        final List<dynamic> data = response['data'] ?? [];
        return data.map((json) => UserModel.fromJson(json)).toList();
      }
      throw Exception(response['message']);
    } catch (e) {
      debugPrint('Error in TouristService (fetchDeletedUsers): $e');
      throw Exception('No pudimos cargar los usuarios eliminados.');
    }
  }

  /// Dispatches a PATCH request to mutate a user's profile or status.
  ///
  /// Utilizes the [cedula] as the primary identifier.
  Future<Map<String, dynamic>> updateUser(
    String cedula,
    Map<String, dynamic> updateData,
  ) async {
    return await _apiClient.patch('/usuarios/$cedula', body: updateData);
  }

  /// Soft-deletes a user account, migrating it to the recycle bin.
  Future<Map<String, dynamic>> deleteUser(String cedula) async {
    return await _apiClient.delete('/usuarios/$cedula');
  }

  /// Recovers a soft-deleted user account by its [cedula].
  ///
  /// Restores the entity to an inactive state pending administrative review.
  Future<Map<String, dynamic>> recoverUser(String cedula) async {
    return await _apiClient.patch('/usuarios/$cedula/recuperar');
  }

  /// Provisions a new administrative user bypassing the public registration pipeline.
  ///
  /// Expects a structured [userData] dictionary complying with the backend's
  /// `UserCreateByAdmin` Pydantic schema constraints.
  Future<Map<String, dynamic>> createAdminUser(
    Map<String, dynamic> userData,
  ) async {
    return await _apiClient.post('/usuarios/admin', userData);
  }
}
