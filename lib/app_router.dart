import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'models/reservation_model.dart';
import 'models/tourist_service_model.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_kanban_screen.dart';
import 'screens/admin_reservation_detail_screen.dart';
import 'screens/admin_reservations_screen.dart';
import 'screens/audit_log_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/details_screen.dart';
import 'screens/my_reservations_screen.dart';
import 'screens/new_password_screen.dart';
import 'screens/password_screen.dart';
import 'screens/photo_gallery_screen.dart';
import 'screens/photo_viewer_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reservation_detail_screen.dart';
import 'screens/verification_screen.dart';
import 'services/auth_service.dart';
import 'services/catalog_service.dart';
import 'services/reservation_service.dart';
import 'services/session_service.dart';
import 'services/url_opener_service.dart';
import 'services/user_service.dart';
import 'theme/app_colors.dart';
import 'utils/date_formatter.dart';

/// The addresses of the client and the rule that says which of them a
/// session may open (ADR-0005).
///
/// A screen navigates with one of these constants, never with an address
/// written by hand. The addresses are text the person reads in the browser,
/// so they are in Spanish.
abstract final class AppRoutes {
  /// The entry of the client: the public cover with the catalog. Anyone can
  /// open it, with or without a session.
  static const String home = '/';

  /// Sign-in and sign-up, a dialog over the page the person is on. Whoever
  /// needs to know whether the person signed in pushes it and waits for its
  /// answer; opened by its address, it stands over the cover.
  static const String login = '/ingresar';

  /// Where whoever forgot their password asks for a link to set a new one.
  static const String passwordRecovery = '/recuperar-contrasena';

  /// Where that link lands. The backend writes this address in the e-mail,
  /// so it cannot change here alone.
  static const String passwordReset = '/restablecer-contrasena';

  /// Where the link of the verification e-mail lands. The backend writes
  /// this address in the e-mail, so it cannot change here alone.
  static const String emailVerification = '/usuarios/verificar-email';

  /// Name of the query parameter that carries the token of a link that
  /// arrived by e-mail.
  static const String tokenParameter = 'token';

  /// The profile of whoever is signed in.
  static const String profile = '/perfil';

  /// The reservations of the tourist who is signed in. Only they can open
  /// it: an administrator books nothing, and the API lists none for them.
  static const String myReservations = '/mis-reservas';

  /// Name of the path parameter that carries the id of a reservation.
  static const String reservationIdParameter = 'id';

  /// The page of the reservation [id] of a tourist. The payment page comes
  /// back to it, so it opens without a session and asks for one itself
  /// (ADR-0010).
  static String reservation(int id) => '$myReservations/$id';

  /// Name of the query parameter that carries, in the address of a
  /// reservation, the transaction the tourist comes back from the payment
  /// page with. The gateway writes it, with others that are not read.
  static const String transactionParameter = 'id';

  /// The transaction [location] carries, or `null` when it carries none.
  static String? returnedTransactionIn(Uri location) {
    final transactionId = location.queryParameters[transactionParameter] ?? '';
    return transactionId.isEmpty ? null : transactionId;
  }

  /// Whether the page at [location] asks for a session itself, keeping its
  /// address, instead of being closed to whoever has none. Only the page of
  /// one reservation does.
  static bool asksForSession(Uri location) =>
      _reservationPath.hasMatch(location.path);

  static final RegExp _reservationPath = RegExp('^$myReservations/\\d+\$');

  /// Where the pages of the packages hang from. It has no page of its own:
  /// the packages are listed on the cover.
  static const String packages = '/paquetes';

  /// Name of the path parameter that carries the id of a package.
  static const String packageIdParameter = 'id';

  /// The page of the package [id]. Anyone can open it, like the cover.
  static String package(int id) => '$packages/$id';

  /// The page with all the photos of the package [id].
  static String packagePhotos(int id) => '${package(id)}/$_photosSegment';

  /// Last part of the address of the page of the photos.
  static const String _photosSegment = 'fotos';

  /// Name of the path parameter that carries the number of a photo.
  static const String photoNumberParameter = 'foto';

  /// The photo [number] of the package [id], large on the viewer. The
  /// first photo is the 1, which is what the counter of the viewer says.
  static String packagePhoto(int id, int number) =>
      '${packagePhotos(id)}/$number';

  /// Last part of the address of the page that confirms a reservation.
  static const String _checkoutSegment = 'reservar';

  /// Name of the query parameter that carries the day to book, written as
  /// the API takes it: `AAAA-MM-DD`.
  static const String dayParameter = 'fecha';

  /// The page that confirms the reservation of the package [id] for [day].
  /// Only a signed-in tourist can open it.
  static String packageCheckout(int id, DateTime day) =>
      '${package(id)}/$_checkoutSegment?$dayParameter=${formatApiDate(day)}';

  /// The day to book that [location] carries, or `null` when it carries
  /// none that is a calendar day.
  ///
  /// Only the text this client writes counts. [DateTime] reads more than a
  /// day and rolls a day that does not exist over to the next month, so a
  /// day that does not come back as it was written is not one.
  static DateTime? bookingDayIn(Uri location) {
    final text = location.queryParameters[dayParameter] ?? '';
    final day = DateTime.tryParse(text);
    return day != null && formatApiDate(day) == text ? day : null;
  }

  /// Whether a session may book a package: only a tourist who is signed in.
  /// An administrator needs a tourist's account for it.
  static bool allowsBooking({
    required bool isAuthenticated,
    required String role,
  }) => isAuthenticated && !_isAdminRole(role);

  /// The home of the administrator.
  static const String admin = '/admin';

  /// The board of packages.
  static const String adminPackages = '/admin/paquetes';

  /// The board of users.
  static const String adminUsers = '/admin/usuarios';

  /// The reservations of every tourist.
  static const String adminReservations = '/admin/reservas';

  /// The page of the reservation [id] of any tourist, for an administrator.
  static String adminReservation(int id) => '$adminReservations/$id';

  /// Who changed what, and when.
  static const String adminAudit = '/admin/auditoria';

  /// The address to open instead of [location], or `null` when [location]
  /// can be opened as it is.
  ///
  /// It is a pure function, so which screen an address leads to for each
  /// kind of session is tested without mounting a screen. An address that
  /// needs a session, or a role the person lacks, opens the entry, which
  /// asks for nothing. The list of the tourist's own reservations and the
  /// page that confirms one are only for a signed-in tourist; without a day
  /// to book, the last one opens the page of its package, where a day is
  /// chosen. The page of one reservation also opens without a session, which
  /// it asks for itself ([asksForSession]), but not for an administrator,
  /// who has none. The link that recovers a password opens with and without
  /// a session, and without its token leads to the page that asks for
  /// another (ADR-0014). An address that has no route is not its business: the
  /// router sends it to the entry on its own.
  ///
  /// The guard runs when an address is asked for, not when a page is closed:
  /// a route must never ask for more than the routes declared under it. The
  /// page of a reservation is the exception, and it asks for the address of
  /// the list when it closes without a session.
  static String? redirect(
    Uri location, {
    required bool isAuthenticated,
    required String role,
  }) {
    final isAdmin = isAuthenticated && _isAdminRole(role);
    final path = location.path;

    if (path == emailVerification) return _hasToken(location) ? null : home;
    if (path == passwordReset) {
      return _hasToken(location) ? null : passwordRecovery;
    }
    if (path == profile) {
      return isAuthenticated ? null : home;
    }
    if (asksForSession(location)) return isAdmin ? home : null;
    if (path == myReservations || path.startsWith('$myReservations/')) {
      return allowsBooking(isAuthenticated: isAuthenticated, role: role)
          ? null
          : home;
    }
    if (path == admin || path.startsWith('$admin/')) {
      return isAdmin ? null : home;
    }
    if (path.startsWith('$packages/') && path.endsWith(_checkoutEnding)) {
      if (!allowsBooking(isAuthenticated: isAuthenticated, role: role)) {
        return home;
      }
      // Without a day there is nothing to confirm: the page of the package
      // is where one is chosen.
      return bookingDayIn(location) == null
          ? path.substring(0, path.length - _checkoutEnding.length)
          : null;
    }
    return null;
  }

  /// Whether [location] carries the token of a link of an e-mail.
  static bool _hasToken(Uri location) =>
      (location.queryParameters[tokenParameter] ?? '').isNotEmpty;

  /// What the path of the page that confirms a reservation ends with.
  static const String _checkoutEnding = '/$_checkoutSegment';

  /// Where a session with [role] lands when the application opens without
  /// an address of its own.
  ///
  /// An administrator lands on the administrator home, and can open the
  /// cover from there; a tourist and a visitor without a session, whose
  /// role is the tourist's, land on the cover.
  static String initialLocation(String role) =>
      _isAdminRole(role) ? admin : home;

  /// Where whoever has just signed in with [role] is taken, or `null` when
  /// they stay on the page they were on.
  ///
  /// A tourist signs in to go on with what they were doing, so the sign-in
  /// closes and leaves them there. An administrator has nothing to do on
  /// the pages of a tourist: they go to the administrator home.
  static String? signInDestination(String role) =>
      _isAdminRole(role) ? admin : null;

  static bool _isAdminRole(String role) =>
      role == 'admin' || role == 'superadmin';
}

/// What the entry tells whoever was left without a session and sent to it:
/// because the API ended the session, or because the person deleted their
/// account. It travels to the cover as the `extra` of the navigation, and the
/// cover paints it above everything else.
///
/// It is told once: `extra` is lost on a reload and when the person leaves
/// the cover.
class EntryNotice {
  /// Creates a notice that reads [message].
  const EntryNotice(this.message);

  /// What the person reads.
  final String message;

  /// The notice for a session the API ended. It gives no reason, because
  /// the client does not know it: the token ran out, the account was
  /// deactivated or its e-mail changed.
  static const EntryNotice sessionEnded = EntryNotice(
    'Tu sesión terminó. Inicia sesión de nuevo para continuar.',
  );
}

/// The address whoever forgot their password had typed at the sign-in, which
/// the page that asks for the link starts with. It travels as the `extra` of
/// the navigation and never in the address of the page, which the browser
/// keeps in its history.
class TypedEmail {
  /// Creates the hand-over of [address].
  const TypedEmail(this.address);

  /// What was typed, which may be empty or not be an address yet.
  final String address;
}

/// The reservation the API has just created, handed over by the page that
/// confirms it to the page of that reservation, which takes the tourist to
/// pay it (ADR-0012). It travels as the `extra` of the navigation.
///
/// Carrying it is the order to pay, so it never goes in the address: `extra`
/// is lost on a reload and when the person comes back to the page, and
/// neither of them takes anyone to pay again.
class NewReservation {
  /// Creates the order to pay [reservation].
  const NewReservation(this.reservation);

  /// The reservation, as the API answered when it created it.
  final Reservation reservation;
}

/// The services the route table hands to the screens it mounts.
///
/// Every one is optional: left out, each screen builds its own, as it does
/// when it is mounted alone; only the public pages get one catalog service
/// for all of them, which the table builds (ADR-0007). A test passes its
/// doubles here to mount the whole application with them and with a session
/// of its own.
class AppServices {
  /// Creates the set; whatever is left out falls back to the real service.
  const AppServices({
    this.authService,
    this.catalogService,
    this.userService,
    this.reservationService,
    this.urlOpenerService,
    SessionService? session,
  }) : _session = session;

  /// Signs in, verifies an e-mail address and recovers a password.
  final AuthService? authService;

  /// Brings and changes the packages.
  final CatalogService? catalogService;

  /// Brings and changes the accounts.
  final UserService? userService;

  /// Books, asks for a payment, cancels and lists reservations.
  final ReservationService? reservationService;

  /// Opens the payment page, and the mail program from the profile, outside
  /// the application.
  final UrlOpenerService? urlOpenerService;

  final SessionService? _session;

  /// The session every screen of the table gets: the one passed in or, if
  /// none was, the only session of the running application (ADR-0004).
  SessionService get session => _session ?? SessionService.shared;
}

/// Path of a child route: [address] without the address of its [parent], so
/// that every address is written once, in [AppRoutes].
String _childPath(String parent, String address) =>
    address.substring(parent == AppRoutes.home ? 1 : parent.length + 1);

/// The id a route of a package carries in its address. The route only
/// matches digits; a number too long to be an id is one no package has.
int _packageIdOf(GoRouterState state) =>
    int.tryParse(state.pathParameters[AppRoutes.packageIdParameter] ?? '') ??
    _noPackageId;

/// An id no package has.
const int _noPackageId = -1;

/// The number of a photo the route of the viewer carries in its address.
/// The route only matches digits; a number too long is one no photo has.
int _photoNumberOf(GoRouterState state) =>
    int.tryParse(state.pathParameters[AppRoutes.photoNumberParameter] ?? '') ??
    _noPhotoNumber;

/// A number no photo has: the first photo is the 1.
const int _noPhotoNumber = 0;

/// The id the route of a reservation carries in its address. The route only
/// matches digits; a number too long to be an id is one no reservation has.
int _reservationIdOf(GoRouterState state) =>
    int.tryParse(
      state.pathParameters[AppRoutes.reservationIdParameter] ?? '',
    ) ??
    _noReservationId;

/// An id no reservation has: the API answers it as one it does not find.
const int _noReservationId = -1;

/// A day no package can be booked for. The guard only lets the address of
/// a checkout through with a day, so this never reaches the API from there;
/// if it ever did, the API would reject it instead of booking some day
/// nobody chose.
final DateTime _noDay = DateTime(0);

/// The package a card handed over when it navigated, or `null` when the
/// address was opened by itself. `extra` belongs to the whole stack an
/// address builds and is lost on a reload, so it is read by its type.
TouristService? _packageIn(Object? extra) =>
    extra is TouristService ? extra : null;

/// The notice the navigation to the entry carried, or `null` when it
/// carried none. Like the package, it is read by its type.
EntryNotice? _noticeIn(Object? extra) => extra is EntryNotice ? extra : null;

/// The address typed at the sign-in, or nothing when the page that recovers
/// a password was opened in any other way. Like the package, it is read by
/// its type.
String _typedEmailIn(Object? extra) => extra is TypedEmail ? extra.address : '';

/// The reservation that was just created, or `null` when the page of a
/// reservation was opened in any other way. Like the package, it is read by
/// its type.
Reservation? _newReservationIn(Object? extra) =>
    extra is NewReservation ? extra.reservation : null;

/// How long the sign-in takes to fade in over the page, and to fade out.
const Duration _dialogFadeDuration = Duration(milliseconds: 200);

/// What a screen reader calls the veil around the sign-in, which closes it.
const String _dialogBarrierLabel = 'Cerrar';

/// Builds the router of the client. This is the only place that does.
///
/// An address other than the entry and the administrator home is a child
/// route: opening it leaves its parent below, so going back has somewhere to
/// go. The addresses keep the `#` that Flutter uses by default, because the
/// verification e-mail already links to one.
///
/// The router does not listen to the session: whoever changes it also
/// navigates, so the guard only runs when an address is asked for.
///
/// The sign-in is the one page that does not cover what is below it: it is
/// a dialog over the page the person was on, and the veil around it, Escape
/// and its own cross close it.
///
/// The public pages (the cover, a package, its photos and the viewer) and
/// the page that confirms a reservation get the same catalog service:
/// opened by its address, each one is mounted over its parents and all of
/// them ask for the catalog, so the one the table builds shares a request
/// that is still in flight (ADR-0007). The administration keeps its own,
/// which never shares.
GoRouter buildAppRouter(AppServices services) {
  final session = services.session;
  final publicCatalog =
      services.catalogService ?? CatalogService(sharesRequestsInFlight: true);

  return GoRouter(
    initialLocation: AppRoutes.initialLocation(session.userRole),
    redirect: (context, state) => AppRoutes.redirect(
      state.uri,
      isAuthenticated: session.isAuthenticated,
      role: session.userRole,
    ),
    // An address without a route opens the entry instead of an error page.
    onException: (context, state, router) => router.go(AppRoutes.home),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => CatalogScreen(
          catalogService: publicCatalog,
          sessionService: session,
          userService: services.userService,
          // A notice is for whoever was left without a session: once
          // someone signs in over the cover there is nothing left to tell.
          notice: session.isAuthenticated
              ? null
              : _noticeIn(state.extra)?.message,
        ),
        routes: [
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.login),
            pageBuilder: (context, state) {
              // The fade shows that the dialog came over the page; whoever
              // asked the system for less motion gets it at once.
              final fadeDuration = MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : _dialogFadeDuration;
              return CustomTransitionPage<bool>(
                key: state.pageKey,
                // The page below stays in view, under the veil.
                opaque: false,
                barrierDismissible: true,
                barrierColor: AppColors.dialogScrim,
                barrierLabel: _dialogBarrierLabel,
                transitionDuration: fadeDuration,
                reverseTransitionDuration: fadeDuration,
                transitionsBuilder: (context, animation, _, child) =>
                    FadeTransition(opacity: animation, child: child),
                child: AuthScreen(
                  authService: services.authService,
                  sessionService: session,
                  userService: services.userService,
                ),
              );
            },
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.passwordRecovery),
            builder: (context, state) => PasswordScreen(
              initialEmail: _typedEmailIn(state.extra),
              authService: services.authService,
              sessionService: session,
            ),
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.passwordReset),
            // The guard only lets this address through with a token.
            builder: (context, state) {
              final query = state.uri.queryParameters;
              final token = query[AppRoutes.tokenParameter] ?? '';
              return NewPasswordScreen(
                // Another link starts from scratch.
                key: ValueKey<String>(token),
                token: token,
                authService: services.authService,
                sessionService: session,
              );
            },
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.emailVerification),
            // The guard only lets this address through with a token.
            builder: (context, state) {
              final query = state.uri.queryParameters;
              return VerificationScreen(
                token: query[AppRoutes.tokenParameter] ?? '',
                authService: services.authService,
                sessionService: session,
              );
            },
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.profile),
            builder: (context, state) => ProfileScreen(
              userService: services.userService,
              reservationService: services.reservationService,
              sessionService: session,
              urlOpenerService: services.urlOpenerService,
            ),
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.myReservations),
            builder: (context, state) => MyReservationsScreen(
              // The state of a parent route carries the whole address, so
              // it tells whether a reservation is open over the list.
              isInFront: state.uri.path == AppRoutes.myReservations,
              reservationService: services.reservationService,
              urlOpenerService: services.urlOpenerService,
              sessionService: session,
            ),
            routes: [
              GoRoute(
                // Only digits are an id: any other text has no route here.
                path: ':${AppRoutes.reservationIdParameter}(\\d+)',
                builder: (context, state) {
                  final id = _reservationIdOf(state);
                  return ReservationDetailScreen(
                    // Another reservation starts from scratch.
                    key: ValueKey<int>(id),
                    reservationId: id,
                    returnedTransactionId: AppRoutes.returnedTransactionIn(
                      state.uri,
                    ),
                    newReservation: _newReservationIn(state.extra),
                    reservationService: services.reservationService,
                    urlOpenerService: services.urlOpenerService,
                    sessionService: session,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            // Only digits are an id: any other text has no route here.
            path:
                '${_childPath(AppRoutes.home, AppRoutes.packages)}'
                '/:${AppRoutes.packageIdParameter}(\\d+)',
            builder: (context, state) {
              final id = _packageIdOf(state);
              return DetailsScreen(
                // The router keeps one page for this route: the key makes
                // another package start from scratch.
                key: ValueKey<int>(id),
                serviceId: id,
                service: _packageIn(state.extra),
                catalogService: publicCatalog,
                sessionService: session,
              );
            },
            routes: [
              GoRoute(
                path: AppRoutes._checkoutSegment,
                builder: (context, state) {
                  final id = _packageIdOf(state);
                  final day = AppRoutes.bookingDayIn(state.uri) ?? _noDay;
                  return CheckoutScreen(
                    // Another package or another day is another
                    // reservation: it starts from scratch.
                    key: ValueKey<String>('$id ${formatApiDate(day)}'),
                    serviceId: id,
                    day: day,
                    service: _packageIn(state.extra),
                    catalogService: publicCatalog,
                    reservationService: services.reservationService,
                    sessionService: session,
                  );
                },
              ),
              GoRoute(
                path: AppRoutes._photosSegment,
                builder: (context, state) {
                  final id = _packageIdOf(state);
                  return PhotoGalleryScreen(
                    key: ValueKey<int>(id),
                    serviceId: id,
                    service: _packageIn(state.extra),
                    catalogService: publicCatalog,
                    sessionService: session,
                  );
                },
                routes: [
                  GoRoute(
                    // Only digits are the number of a photo.
                    path: ':${AppRoutes.photoNumberParameter}(\\d+)',
                    builder: (context, state) {
                      final id = _packageIdOf(state);
                      return PhotoViewerScreen(
                        // The number of the photo stays out of the key:
                        // another photo of the same package is the same
                        // viewer, which only changes what it shows.
                        key: ValueKey<int>(id),
                        serviceId: id,
                        photoNumber: _photoNumberOf(state),
                        service: _packageIn(state.extra),
                        catalogService: publicCatalog,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (context, state) => AdminDashboardScreen(
          userService: services.userService,
          sessionService: session,
          urlOpenerService: services.urlOpenerService,
        ),
        routes: [
          GoRoute(
            path: _childPath(AppRoutes.admin, AppRoutes.adminPackages),
            builder: (context, state) => AdminKanbanScreen(
              entityType: 'paquetes',
              catalogService: services.catalogService,
              userService: services.userService,
            ),
          ),
          GoRoute(
            path: _childPath(AppRoutes.admin, AppRoutes.adminUsers),
            builder: (context, state) => AdminKanbanScreen(
              entityType: 'usuarios',
              catalogService: services.catalogService,
              userService: services.userService,
            ),
          ),
          GoRoute(
            path: _childPath(AppRoutes.admin, AppRoutes.adminReservations),
            builder: (context, state) => AdminReservationsScreen(
              // As with the list of a tourist: whether a reservation is open
              // over it.
              isInFront: state.uri.path == AppRoutes.adminReservations,
              reservationService: services.reservationService,
              sessionService: session,
              urlOpenerService: services.urlOpenerService,
              userService: services.userService,
            ),
            routes: [
              GoRoute(
                // Only digits are an id: any other text has no route here.
                path: ':${AppRoutes.reservationIdParameter}(\\d+)',
                builder: (context, state) {
                  final id = _reservationIdOf(state);
                  return AdminReservationDetailScreen(
                    // Another reservation starts from scratch.
                    key: ValueKey<int>(id),
                    reservationId: id,
                    reservationService: services.reservationService,
                    sessionService: session,
                    urlOpenerService: services.urlOpenerService,
                    userService: services.userService,
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: _childPath(AppRoutes.admin, AppRoutes.adminAudit),
            builder: (context, state) => const AuditLogScreen(),
          ),
        ],
      ),
    ],
  );
}
