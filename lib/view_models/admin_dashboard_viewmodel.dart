import 'package:flutter/foundation.dart';
import '../services/user_service.dart';

/// State of the home of the administration: the name to greet with.
///
/// The name is a courtesy. When the profile does not arrive there is none,
/// and nobody is told: everything else on the page works without it.
class AdminDashboardViewModel extends ChangeNotifier {
  /// Creates the ViewModel, with nothing asked for yet.
  AdminDashboardViewModel(this._userService);

  final UserService _userService;

  bool _isLoading = false;
  String _firstName = '';
  bool _isDisposed = false;

  /// Whether the profile is being asked for.
  bool get isLoading => _isLoading;

  /// The first name of whoever is signed in, or empty when it is not known.
  String get firstName => _firstName;

  /// Asks for the profile of whoever is signed in.
  Future<void> loadAdminProfile() async {
    _isLoading = true;
    _notify();

    final result = await _userService.fetchMyProfile();

    final profile = result['data'];
    if (result['success'] == true && profile is Map) {
      _firstName = profile['first_name']?.toString().trim() ?? '';
    }
    _isLoading = false;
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
    super.dispose();
  }
}
