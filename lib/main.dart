import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'app_router.dart';
import 'services/session_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint(
      "Aviso: No se pudo cargar el archivo .env físico. "
      "Se asumirá el uso de variables de entorno inyectadas por compilación (--dart-define).",
    );
  }

  // The one session is restored before the first frame, so no screen has to
  // guess whether someone is signed in (ADR-0004).
  await SessionService.shared.checkExistingSession();

  runApp(const EcoturApp());
}

/// Custom Scroll Behavior to enable mouse dragging on Web/Desktop.
/// Flutter naturally disables mouse dragging for PageViews and ScrollViews on Web.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}

/// Root of the client: names the application, hands the "Arrozal" theme to
/// every screen and mounts the router that gives each screen its address.
///
/// It also listens to the session: when the API ends it, this is who takes
/// the person back to the entry and has it say why, so no ViewModel has to
/// navigate. A page that asks for the session itself is left where it is.
class EcoturApp extends StatefulWidget {
  /// Services the router hands to the screens; a test passes its doubles
  /// and its own session here.
  final AppServices services;

  /// Creates the root widget of the client.
  const EcoturApp({super.key, this.services = const AppServices()});

  @override
  State<EcoturApp> createState() => _EcoturAppState();
}

class _EcoturAppState extends State<EcoturApp> {
  /// Built once: a router rebuilt with the widget would forget where the
  /// person is.
  late final GoRouter _router;

  /// The session of the screens the router mounts.
  late final SessionService _session;

  @override
  void initState() {
    super.initState();
    _session = widget.services.session;
    _router = buildAppRouter(widget.services);
    _session.addListener(_onSessionChange);
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChange);
    _router.dispose();
    super.dispose();
  }

  /// When the API ended the session, goes to the entry with the notice that
  /// says so. go() replaces the stack: nothing that asked for the session
  /// stays below.
  ///
  /// The page of a reservation stays open: it asks for the session there,
  /// and its address is what whoever comes back from paying has (ADR-0010).
  void _onSessionChange() {
    if (!_session.sessionExpired) return;
    // Lowered before navigating, so the person is told once. Lowering it
    // calls this listener again, which then finds nothing to do.
    _session.acknowledgeExpiry();
    final location = _router.routerDelegate.currentConfiguration.uri;
    if (AppRoutes.asksForSession(location)) return;
    _router.go(AppRoutes.home, extra: EntryNotice.sessionEnded);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Ecotur ASOPRADO',
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: buildAppTheme(),
      routerConfig: _router,
    );
  }
}
