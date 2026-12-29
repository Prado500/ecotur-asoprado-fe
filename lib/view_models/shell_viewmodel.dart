import 'package:flutter/foundation.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';

/// What the common frame offers to whoever looks at it: the account, the
/// way to close the session and the way to write to or call the addresses
/// and phones the frame shows.
///
/// It listens to the one session (ADR-0004) and passes its changes on, so the
/// account in the top bar changes by itself when someone signs in or out. It
/// does not navigate: the frame decides where to go after [signOut].
class ShellViewModel extends ChangeNotifier {
  /// Creates the ViewModel over [_session], which it starts listening to,
  /// and [_urlOpener], which opens what the frame links to.
  ShellViewModel(this._session, this._urlOpener) {
    _session.addListener(notifyListeners);
  }

  final SessionService _session;
  final UrlOpenerService _urlOpener;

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

  /// Opens the mail program with a message to [address], and says whether
  /// it could be opened. The address goes as it is shown.
  Future<bool> openEmail(String address) =>
      _urlOpener.openContact('mailto:$address');

  /// Opens the dialer with [phone], and says whether it could be opened.
  ///
  /// The phone comes as it is shown, in groups of digits; the dialer gets
  /// the digits alone, with no country prefix.
  Future<bool> openPhone(String phone) =>
      _urlOpener.openContact('tel:${phone.replaceAll(RegExp(r'\s'), '')}');

  @override
  void dispose() {
    _session.removeListener(notifyListeners);
    super.dispose();
  }
}
