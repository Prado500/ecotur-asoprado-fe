import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../services/session_service.dart';
import '../models/user_model.dart';

/// Whether the screen may offer the user form to whoever is signed in.
enum AdminUserFormAccess {
  /// The role of the session has not been read yet.
  checking,

  /// The form can be filled in and sent.
  granted,

  /// Whoever is signed in may not create an account.
  denied,
}

/// Holds the state of the form that creates or edits a user account.
///
/// Whoever manages users may edit an account. Only a superadmin creates one:
/// the account of a tourist is born when its owner signs up, because nobody
/// accepts the terms and conditions for someone else.
class AdminUserFormViewModel extends ChangeNotifier {
  final UserService _userService;
  final SessionService _sessionService;
  final UserModel? userToEdit;

  final TextEditingController cedulaController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;
  String _selectedRole = 'admin';
  bool _isRoleResolved = false;
  bool _isDisposed = false;

  /// Injects domain services and evaluates the presence of an injected entity.
  AdminUserFormViewModel(
    this._userService,
    this._sessionService, {
    this.userToEdit,
  }) {
    if (userToEdit != null) {
      cedulaController.text = userToEdit!.cedula;
      firstNameController.text = userToEdit!.firstName;
      lastNameController.text = userToEdit!.lastName;
      phoneController.text = userToEdit!.phone ?? '';
      emailController.text = userToEdit!.email;
    }
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;

  /// The role the new account will have. It starts on administrator: a
  /// superadmin creates administrators and superadmins, never tourists.
  String get selectedRole => _selectedRole;

  bool get isEditMode => userToEdit != null;
  bool get isSuperAdmin => _sessionService.userRole == 'superadmin';

  /// What the screen may offer: the form, the notice that says who creates
  /// accounts, or a placeholder while the role is still unknown.
  ///
  /// The session starts as a tourist until its token is read, so a creation
  /// form is decided only after [loadRole]: before that, a superadmin would be
  /// told that they may not create accounts. Editing does not depend on the
  /// role, so it never waits.
  AdminUserFormAccess get access {
    if (isEditMode) return AdminUserFormAccess.granted;
    if (!_isRoleResolved) return AdminUserFormAccess.checking;
    return isSuperAdmin
        ? AdminUserFormAccess.granted
        : AdminUserFormAccess.denied;
  }

  /// Reads the role of whoever is signed in from the stored session.
  ///
  /// The role counts as known even when there is no session or reading it
  /// fails: in both cases nobody is a superadmin, and the screen must not
  /// stay waiting.
  Future<void> loadRole() async {
    try {
      await _sessionService.checkExistingSession();
    } finally {
      _isRoleResolved = true;
      // The screen may have been closed while the session was being read.
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Mutates the selected hierarchical role during creation mode.
  void setRole(String role) {
    _selectedRole = role;
    notifyListeners();
  }

  /// Generates a strict schema payload excluding immutable parameters.
  Map<String, dynamic> _buildUpdatePayload() {
    return {
      "first_name": firstNameController.text.trim(),
      "last_name": lastNameController.text.trim(),
      "phone": phoneController.text.trim(),
      "email": emailController.text.trim(),
    };
  }

  /// Generates a complete creation payload inclusive of the dynamically selected role.
  Map<String, dynamic> _buildAdminCreationPayload() {
    return {
      "cedula": cedulaController.text.trim(),
      "first_name": firstNameController.text.trim(),
      "last_name": lastNameController.text.trim(),
      "phone": phoneController.text.trim(),
      "email": emailController.text.trim(),
      "password": passwordController.text.trim(),
      "role": _selectedRole,
      "data_consent": true,
      "is_active": true,
    };
  }

  /// Creates the account with the role chosen in the form.
  ///
  /// Only a superadmin creates accounts, through the route that is theirs
  /// alone. Whoever is not one never gets the form, and if this is called
  /// anyway it calls no service: the public sign-up would accept the terms in
  /// the name of the owner of the account.
  Future<void> saveUser() async {
    if (!isSuperAdmin) return;

    _setLoading(true);
    clearError();

    final payload = _buildAdminCreationPayload();
    final result = await _userService.createAdminUser(payload);

    _handleResponse(result);
  }

  /// Dispatches the partial update payload targeting the immutable [cedula].
  Future<void> updateUser() async {
    if (userToEdit == null) return;
    _setLoading(true);
    clearError();

    final payload = _buildUpdatePayload();
    final result = await _userService.updateUser(userToEdit!.cedula, payload);

    _handleResponse(result);
  }

  void _handleResponse(Map<String, dynamic> result) {
    _setLoading(false);
    if (result['success']) {
      _isSuccess = true;
      notifyListeners();
    } else {
      _setError(result['message']);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() => _errorMessage = null;

  @override
  void dispose() {
    _isDisposed = true;
    cedulaController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
