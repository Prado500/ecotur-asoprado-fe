import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'models/tourist_service_model.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_kanban_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/details_screen.dart';
import 'screens/password_screen.dart';
import 'screens/photo_gallery_screen.dart';
import 'screens/photo_viewer_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/verification_screen.dart';
import 'services/auth_service.dart';
import 'services/catalog_service.dart';
import 'services/session_service.dart';
import 'services/user_service.dart';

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

  /// Sign-in and sign-up.
  static const String login = '/ingresar';

  /// The notice about recovering a password.
  static const String passwordRecovery = '/recuperar-contrasena';

  /// Where the link of the verification e-mail lands. The backend writes
  /// this address in the e-mail, so it cannot change here alone.
  static const String emailVerification = '/usuarios/verificar-email';

  /// Name of the query parameter that carries the token of that link.
  static const String tokenParameter = 'token';

  /// The profile of whoever is signed in.
  static const String profile = '/perfil';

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

  /// The home of the administrator.
  static const String admin = '/admin';

  /// The board of packages.
  static const String adminPackages = '/admin/paquetes';

  /// The board of users.
  static const String adminUsers = '/admin/usuarios';

  /// The address to open instead of [location], or `null` when [location]
  /// can be opened as it is.
  ///
  /// It is a pure function, so which screen an address leads to for each
  /// kind of session is tested without mounting a screen. An address that
  /// needs a session, or a role the person lacks, opens the entry, which
  /// asks for nothing. An address that has no route is not its business:
  /// the router sends it to the entry on its own.
  ///
  /// The guard runs when an address is asked for, not when a page is closed:
  /// a route must never ask for more than the routes declared under it.
  static String? redirect(
    Uri location, {
    required bool isAuthenticated,
    required String role,
  }) {
    final isAdmin = isAuthenticated && _isAdminRole(role);
    final path = location.path;

    if (path == emailVerification) {
      final token = location.queryParameters[tokenParameter];
      return (token == null || token.isEmpty) ? home : null;
    }
    if (path == profile) {
      return isAuthenticated ? null : home;
    }
    if (path == admin || path.startsWith('$admin/')) {
      return isAdmin ? null : home;
    }
    return null;
  }

  /// Where a session with [role] lands: when the application opens without
  /// an address of its own, and right after signing in.
  ///
  /// An administrator lands on the administrator home, and can open the
  /// cover from there; a tourist and a visitor without a session, whose
  /// role is the tourist's, land on the cover.
  static String initialLocation(String role) =>
      _isAdminRole(role) ? admin : home;

  static bool _isAdminRole(String role) =>
      role == 'admin' || role == 'superadmin';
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
    SessionService? session,
  }) : _session = session;

  /// Signs in and verifies an e-mail address.
  final AuthService? authService;

  /// Brings and changes the packages.
  final CatalogService? catalogService;

  /// Brings and changes the accounts.
  final UserService? userService;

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

/// The package a card handed over when it navigated, or `null` when the
/// address was opened by itself. `extra` belongs to the whole stack an
/// address builds and is lost on a reload, so it is read by its type.
TouristService? _packageIn(Object? extra) =>
    extra is TouristService ? extra : null;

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
/// The public pages (the cover, a package, its photos and the viewer) get
/// the same catalog service: opened by its address, each one is mounted
/// over its parents and all of them ask for the catalog, so the one the
/// table builds shares a request that is still in flight (ADR-0007). The
/// administration keeps its own, which never shares.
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
        ),
        routes: [
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.login),
            builder: (context, state) => AuthScreen(
              authService: services.authService,
              sessionService: session,
              userService: services.userService,
            ),
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.passwordRecovery),
            builder: (context, state) => const PasswordScreen(),
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.emailVerification),
            // The guard only lets this address through with a token.
            builder: (context, state) {
              final query = state.uri.queryParameters;
              return VerificationScreen(
                token: query[AppRoutes.tokenParameter] ?? '',
                authService: services.authService,
              );
            },
          ),
          GoRoute(
            path: _childPath(AppRoutes.home, AppRoutes.profile),
            builder: (context, state) => ProfileScreen(sessionService: session),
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
        builder: (context, state) =>
            AdminDashboardScreen(userService: services.userService),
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
        ],
      ),
    ],
  );
}
