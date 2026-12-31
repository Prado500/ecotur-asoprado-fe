import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../models/user_model.dart';
import '../services/reservation_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../utils/date_formatter.dart';
import '../utils/validators.dart';

/// One of the three values of the account its owner can change. The e-mail
/// address is not one of them: whoever held an open session could otherwise
/// move the account to an address of their own.
enum ProfileField {
  /// First names.
  firstName('first_name'),

  /// Last names.
  lastName('last_name'),

  /// Mobile number, which the API does not require.
  phone('phone');

  const ProfileField(this.apiName);

  /// The name the API gives the value, in what is sent and in a rejection.
  final String apiName;
}

/// What became of the last attempt to save the profile.
enum ProfileSaveResult {
  /// Nothing was sent: a value does not pass its rule, or another attempt
  /// is still running.
  notSent,

  /// Nothing was sent because no value differs from the account's.
  unchanged,

  /// The API saved the changes and the session goes on.
  saved,

  /// The API did not save the changes.
  failed,
}

/// State of the profile page: the account of whoever is signed in, as the
/// API gives it, and what the person can do with it: change three of its
/// values, close the session and, a tourist, delete the account. Deleting it
/// cancels no reservation, so the page asks first for the ones that are
/// still active (ADR-0013).
///
/// It does not navigate. Deleting the account closes the session here, and
/// what it returns tells the page that it has to leave.
class ProfileViewModel extends ChangeNotifier {
  /// Creates the ViewModel with no account loaded yet.
  ProfileViewModel(this._userService, this._reservationService, this._session);

  /// The role of whoever books, the only one that can delete its account.
  static const String _touristRole = 'tourist';

  /// What is said when the API gave no message of its own.
  static const String _noMessage = 'No pudimos leer la respuesta del servidor.';

  /// What the entry says after an account was deleted, when the API did not
  /// send its own words.
  static const String _accountDeleted = 'Tu cuenta fue eliminada.';

  final UserService _userService;
  final ReservationService _reservationService;
  final SessionService _session;

  UserModel? _user;
  bool _isLoading = false;
  String? _loadErrorMessage;
  bool _isSaving = false;
  ProfileSaveResult? _saveResult;
  String? _saveErrorMessage;
  final Map<ProfileField, String> _rejections = {};
  bool _isCheckingReservations = false;
  bool _isDeleting = false;
  String? _deleteErrorMessage;
  bool _isDisposed = false;

  /// The account, or `null` while it has not arrived.
  UserModel? get user => _user;

  /// Whether the account is being asked for.
  bool get isLoading => _isLoading;

  /// What went wrong when asking for the account, or `null`.
  String? get loadErrorMessage => _loadErrorMessage;

  /// Whether the changes are being sent.
  bool get isSaving => _isSaving;

  /// What became of the last attempt to save, or `null` before the first
  /// one and while one runs.
  ProfileSaveResult? get saveResult => _saveResult;

  /// What the API said when it did not save and named no value, or `null`.
  /// A rejection that names a value is in [rejectionOf].
  String? get saveErrorMessage => _saveErrorMessage;

  /// Whether the account is a tourist's. A tourist asks ASOPRADO for another
  /// e-mail address; an administrative account is ASOPRADO's own.
  bool get isTourist => _user?.role == _touristRole;

  /// Whether the account can be deleted by its owner: only a tourist's. The
  /// API refuses it to an administrative account.
  bool get canDeleteAccount => isTourist;

  /// Whether the active reservations are being asked for, before deleting
  /// the account.
  bool get isCheckingReservations => _isCheckingReservations;

  /// Whether the account is being deleted, or already was.
  bool get isDeleting => _isDeleting;

  /// Why the account was not deleted, or `null`: what the API said when it
  /// refused, or when its reservations could not be read.
  String? get deleteErrorMessage => _deleteErrorMessage;

  /// Asks the API for the account of whoever is signed in. It is also how a
  /// failed load is tried again.
  Future<void> loadProfile() async {
    if (_isLoading) return;
    _isLoading = true;
    _loadErrorMessage = null;
    _notify();

    final result = await _userService.fetchMyProfile();

    final data = result['data'];
    if (result['success'] == true && data is Map<String, dynamic>) {
      _user = UserModel.fromJson(data);
    } else {
      _loadErrorMessage = result['message']?.toString() ?? _noMessage;
    }
    _isLoading = false;
    _notify();
  }

  /// The message for [value] as the value of [field], or `null` when it
  /// passes its rule. The rules are the ones of the sign-up.
  String? validate(ProfileField field, String? value) => switch (field) {
    ProfileField.firstName => Validators.firstName(value),
    ProfileField.lastName => Validators.lastName(value),
    ProfileField.phone => Validators.optionalPhone(value),
  };

  /// What the API said about [field] when it rejected the last attempt to
  /// save, or `null`.
  String? rejectionOf(ProfileField field) => _rejections[field];

  /// Tells the state that the person changed [field]: what the API said
  /// about its old value no longer applies.
  void onFieldEdited(ProfileField field) {
    if (_rejections.remove(field) != null) _notify();
  }

  /// Sends to the API the values that differ from the account's, and only
  /// those. The values go without the spaces around them.
  ///
  /// Nothing is sent when a value does not pass its rule or when none
  /// changed. A phone that was emptied goes as `null`, which is how the API
  /// gives an account without one. When the API rejects a value by its name
  /// the message stays with that value ([rejectionOf]); any other failure
  /// is in [saveErrorMessage].
  Future<ProfileSaveResult> save({
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    final user = _user;
    if (user == null || _isSaving) return ProfileSaveResult.notSent;

    final values = {
      ProfileField.firstName: firstName.trim(),
      ProfileField.lastName: lastName.trim(),
      ProfileField.phone: phone.trim(),
    };
    final current = {
      ProfileField.firstName: user.firstName,
      ProfileField.lastName: user.lastName,
      ProfileField.phone: user.phone ?? '',
    };

    _rejections.clear();
    _saveErrorMessage = null;
    if (values.entries.any(
      (entry) => validate(entry.key, entry.value) != null,
    )) {
      return _endSave(ProfileSaveResult.notSent);
    }

    final changes = <String, dynamic>{
      for (final MapEntry(key: field, value: value) in values.entries)
        if (value != current[field])
          field.apiName: value.isEmpty ? null : value,
    };
    if (changes.isEmpty) return _endSave(ProfileSaveResult.unchanged);

    _isSaving = true;
    _saveResult = null;
    _notify();

    final result = await _userService.updateUser(user.cedula, changes);
    _isSaving = false;

    if (result['success'] != true) {
      final message = result['message']?.toString() ?? _noMessage;
      final rejected = ProfileField.values
          .where((field) => field.apiName == result['field'])
          .firstOrNull;
      if (rejected != null) {
        _rejections[rejected] = message;
      } else {
        _saveErrorMessage = message;
      }
      return _endSave(ProfileSaveResult.failed);
    }

    final data = result['data'];
    if (data is Map<String, dynamic>) _user = UserModel.fromJson(data);
    return _endSave(ProfileSaveResult.saved);
  }

  /// The reservations of the tourist that are still active, from today on,
  /// or `null` when they could not be read, or are already being asked for.
  /// A failure is never an empty list: [deleteErrorMessage] says why, and the
  /// account must not be deleted without knowing.
  Future<List<Reservation>?> fetchActiveReservations() async {
    if (_isCheckingReservations) return null;
    _isCheckingReservations = true;
    _deleteErrorMessage = null;
    _notify();

    List<Reservation>? active;
    try {
      active = await _reservationService.fetchMine();
    } catch (e) {
      _deleteErrorMessage = e.toString().replaceAll('Exception: ', '');
    }
    _isCheckingReservations = false;
    _notify();
    return active;
  }

  /// The ones of [active] that can still be cancelled: those from tomorrow
  /// on. One for today no longer can.
  List<Reservation> cancellableAmong(List<Reservation> active) {
    final today = todayInColombia();
    return [
      for (final reservation in active)
        if (reservation.reservationDate.isAfter(today)) reservation,
    ];
  }

  /// Deletes the account and closes the session. Returns what the API said
  /// about it, for the entry to show, or `null` when the account was not
  /// deleted: the session then goes on and [deleteErrorMessage] says why.
  ///
  /// It does nothing for an account that cannot delete itself or while a
  /// request runs.
  Future<String?> deleteAccount() async {
    final user = _user;
    if (user == null || !canDeleteAccount || _isDeleting) return null;
    _isDeleting = true;
    _deleteErrorMessage = null;
    _notify();

    final result = await _userService.deleteUser(user.cedula);

    if (result['success'] != true) {
      _deleteErrorMessage = result['message']?.toString() ?? _noMessage;
      _isDeleting = false;
      _notify();
      return null;
    }

    // It stays as deleting: the page leaves, and nothing here can be done
    // with an account that is gone.
    await _session.destroySession();
    final data = result['data'];
    final message = data is Map ? data['message']?.toString() : null;
    return message ?? _accountDeleted;
  }

  /// Closes the session. The session tells whoever listens to it.
  Future<void> signOut() => _session.destroySession();

  /// Keeps [result] as what became of the attempt to save, tells the
  /// listeners and hands it back.
  ProfileSaveResult _endSave(ProfileSaveResult result) {
    _saveResult = result;
    _notify();
    return result;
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
