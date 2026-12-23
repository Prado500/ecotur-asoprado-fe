import 'package:flutter/material.dart';
import '../services/session_service.dart';

/// ViewModel orchestrating the Profile screen presentation state.
/// It consumes [SessionService] to close the session.
class ProfileViewModel extends ChangeNotifier {
  final SessionService _sessionService;

  bool _isLoading = false;
  String? _errorMessage;

  /// Injects the session service, the only one this screen uses today.
  ProfileViewModel(this._sessionService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Prepares the structure to fetch the user's profile data.
  Future<void> loadUserProfile() async {
    _isLoading = true;
    notifyListeners();

    // Await _touristService.fetchMyProfile() once the backend endpoint is fully integrated.
    await Future.delayed(const Duration(milliseconds: 500));

    _isLoading = false;
    notifyListeners();
  }

  /// Executes the logout operation and clears the global session state.
  /// The [SessionService] will broadcast this mutation globally.
  Future<void> performLogout() async {
    await _sessionService.destroySession();
  }
}
