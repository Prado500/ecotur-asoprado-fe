import 'package:ecotur_app/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/verification_screen.dart';
import 'services/session_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_dimens.dart';
import 'theme/app_text_style.dart';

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

/// Root of the client: names the application and hands the "Arrozal" theme
/// to every screen.
class EcoturApp extends StatelessWidget {
  /// Creates the root widget of the client.
  const EcoturApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecotur ASOPRADO',
      debugShowCheckedModeBanner: false,
      scrollBehavior: AppScrollBehavior(),
      theme: _buildTheme(),

      initialRoute: '/',
      onGenerateRoute: (settings) {
        // Parsing of incoming URL
        final uri = Uri.parse(settings.name ?? '');

        // Identification of user's origin path (verification screen is only triggered if the user comes from the e-mail verification link)
        if (uri.path == '/usuarios/verificar-email') {
          final token = uri.queryParameters['token'];

          if (token != null && token.isNotEmpty) {
            return MaterialPageRoute(
              builder: (context) => VerificationScreen(token: token),
            );
          }
        }

        // Default Route (Fallback)
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      },
    );
  }
}

/// Border of a field in one of its states; only the colour and the width
/// change between them.
OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: AppRadii.field,
    borderSide: BorderSide(color: color, width: width),
  );
}

/// Builds the only theme of the client from the constants of `lib/theme/`.
///
/// The look of buttons, fields, sheets, dialogs and notices is decided here,
/// so the base components of `lib/widgets/common/` only add what Material
/// does not give.
ThemeData _buildTheme() {
  const buttonMinimumSize = Size(AppSizes.touchTarget, AppSizes.touchTarget);
  const buttonPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.xl,
    vertical: AppSpacing.sm,
  );

  return ThemeData(
    // Flutter makes buttons and fields more compact on a desktop by default;
    // the standard density keeps their 48 px on every platform. A checkbox
    // also needs its own tap target size: see checkboxTheme below.
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: const ColorScheme.light(
      primary: AppColors.info,
      onPrimary: AppColors.onForest,
      secondary: AppColors.forest,
      onSecondary: AppColors.onForest,
      error: AppColors.danger,
      onError: AppColors.onForest,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
      surfaceTint: Colors.transparent,
    ),
    fontFamily: AppTextStyles.bodyFamily,
    textTheme: const TextTheme(
      displayLarge: AppTextStyles.displayLarge,
      displayMedium: AppTextStyles.displaySmall,
      displaySmall: AppTextStyles.displaySmall,
      headlineLarge: AppTextStyles.h1,
      headlineMedium: AppTextStyles.h2,
      headlineSmall: AppTextStyles.h3,
      titleLarge: AppTextStyles.h3,
      titleMedium: AppTextStyles.bodyStrong,
      titleSmall: AppTextStyles.bodySmallStrong,
      bodyLarge: AppTextStyles.body,
      bodyMedium: AppTextStyles.body,
      bodySmall: AppTextStyles.bodySmall,
      labelLarge: AppTextStyles.bodySmallStrong,
      labelMedium: AppTextStyles.labelStrong,
      labelSmall: AppTextStyles.label,
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: AppTextStyles.h3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.action,
        foregroundColor: AppColors.onAction,
        disabledBackgroundColor: AppColors.disabledFill,
        disabledForegroundColor: AppColors.disabledText,
        minimumSize: buttonMinimumSize,
        padding: buttonPadding,
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.bodyStrong,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: AppColors.disabledFill,
        disabledForegroundColor: AppColors.disabledText,
        minimumSize: buttonMinimumSize,
        padding: buttonPadding,
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.line),
        textStyle: AppTextStyles.bodyStrong,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.info,
        disabledForegroundColor: AppColors.disabledText,
        minimumSize: buttonMinimumSize,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.bodySmallStrong,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
      helperStyle: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
      helperMaxLines: 2,
      errorStyle: AppTextStyles.label.copyWith(color: AppColors.danger),
      errorMaxLines: 2,
      prefixIconColor: AppColors.inkMuted,
      suffixIconColor: AppColors.inkMuted,
      border: _fieldBorder(AppColors.line),
      enabledBorder: _fieldBorder(AppColors.line),
      disabledBorder: _fieldBorder(AppColors.line),
      focusedBorder: _fieldBorder(AppColors.info, width: 2),
      errorBorder: _fieldBorder(AppColors.danger),
      focusedErrorBorder: _fieldBorder(AppColors.danger, width: 2),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      modalBackgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.sheet),
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.field),
      titleTextStyle: AppTextStyles.h3,
      contentTextStyle: AppTextStyles.body,
    ),
    // The notice paints its own background (AppNotice), so the bar that
    // carries it stays invisible.
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.all(AppSpacing.md),
    ),
    checkboxTheme: CheckboxThemeData(
      // On a desktop Material shrinks the tap target of a checkbox to 40 px,
      // whatever the density; padded keeps it at 48 px on every platform.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.info
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.onForest),
      // A marked box needs no outline of another colour, and a box whose
      // acceptance is missing is outlined in the colour of an error.
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.error)
              ? AppColors.danger
              : states.contains(WidgetState.selected)
              ? AppColors.info
              : AppColors.inkMuted,
          width: 2,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
  );
}
