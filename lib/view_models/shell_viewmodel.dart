import 'package:flutter/foundation.dart';
import '../services/session_service.dart';

/// What the common frame offers to whoever looks at it, and the way to
/// close the session.
///
/// It listens to the one session (ADR-0004) and passes its changes on, so the
/// account in the top bar changes by itself when someone signs in or out. It
/// does not navigate: the frame decides where to go after [signOut].
class ShellViewModel extends ChangeNotifier {
  /// Creates the ViewModel over [_session] and starts listening to it.
  ShellViewModel(this._session) {
    _session.addListener(notifyListeners);
  }

  final SessionService _session;

  /// Whether someone is signed in. Without a session the frame offers the
  /// sign-in; with one, the profile and the way to sign out.
  bool get isSignedIn => _session.isAuthenticated;

  /// Whether the frame offers the way to the administrator home: only to a
  /// signed-in administrator or superadministrator.
  bool get canOpenAdminPanel =>
      isSignedIn &&
      (_session.userRole == 'admin' || _session.userRole == 'superadmin');

  /// Closes the session. The session tells its listeners, and so does this
  /// ViewModel.
  Future<void> signOut() => _session.destroySession();

  @override
  void dispose() {
    _session.removeListener(notifyListeners);
    super.dispose();
  }
}
