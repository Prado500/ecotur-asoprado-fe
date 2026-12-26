import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/responsive_helper.dart';
import '../utils/ui_helpers.dart';
import '../utils/validators.dart';
import '../view_models/login_viewmodel.dart';
import '../view_models/register_viewmodel.dart';
import '../widgets/auth/register_form.dart';
import '../widgets/auth/register_success.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_text_field.dart';
import 'admin_dashboard_screen.dart';
import 'catalog_screen.dart';
import 'password_screen.dart';

/// The two forms the authentication screen can show.
enum AuthMode {
  /// Sign in with an existing account.
  login,

  /// Create a new account.
  register,
}

/// Sign-in and sign-up in one screen. The photo, the logotype and the
/// selector stay in place; only the form below them changes between the two
/// modes. After a sign-up, the form gives its place to the notice that says
/// which inbox to check.
///
/// On a phone the photo is a strip at the top and the form sits on a sheet
/// below it, and both scroll together; from 600 px on, the photo takes the
/// left half and the form the right one.
class AuthScreen extends StatefulWidget {
  /// Form shown when the screen opens.
  final AuthMode initialMode;

  /// Sends the sign-in; a test may pass its own.
  final AuthService? authService;

  /// Keeps the session after a sign-in; a test may pass its own.
  final SessionService? sessionService;

  /// Loads the terms and sends the sign-up; a test may pass its own.
  final UserService? userService;

  /// Creates the authentication screen.
  const AuthScreen({
    super.key,
    this.initialMode = AuthMode.login,
    this.authService,
    this.sessionService,
    this.userService,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  /// Share of the window height that the photo takes on a phone.
  static const double _phoneHeaderFraction = 0.25;

  /// Share of the window height left above the logotype from 600 px on. The
  /// block hangs from there instead of being centred, so the selector does
  /// not move when the short form gives way to the long one; and the share
  /// is small enough for the sign-in to fit in the window of a laptop.
  static const double _wideTopInsetFraction = 0.08;

  /// Height of the logotype above the form; it is shown whole.
  static const double _phoneLogoHeight = 96;
  static const double _wideLogoHeight = 112;

  static const Duration _formSwitchDuration = Duration(milliseconds: 260);

  late AuthMode _mode;
  late final LoginViewModel _loginViewModel;
  late final RegisterViewModel _registerViewModel;
  final _loginFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;

    _loginViewModel = LoginViewModel(
      widget.authService ?? AuthService(),
      widget.sessionService ?? SessionService.shared,
    )..addListener(_onLoginViewModelChange);

    _registerViewModel = RegisterViewModel(widget.userService ?? UserService());
    if (_mode == AuthMode.register) _registerViewModel.loadTerms();
  }

  void _onLoginViewModelChange() {
    if (_loginViewModel.errorMessage != null) {
      UIHelpers.showSnackBar(
        context,
        _loginViewModel.errorMessage!,
        isError: true,
      );
      _loginViewModel.clearError();
    }
  }

  @override
  void dispose() {
    _loginViewModel.removeListener(_onLoginViewModelChange);
    _loginViewModel.dispose();
    _registerViewModel.dispose();
    super.dispose();
  }

  void _handleLoginSubmission() async {
    // Enter in the password field also lands here, and it does not know
    // that the button is disabled while the request runs.
    if (_loginViewModel.isLoading) return;
    if (!_loginFormKey.currentState!.validate()) return;
    final role = await _loginViewModel.performLogin();
    if (!mounted) return;

    if (role != null) {
      final target = (role == 'admin' || role == 'superadmin')
          ? const AdminDashboardScreen()
          : const CatalogScreen();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => target),
      );
    }
  }

  void _handlePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PasswordScreen()),
    );
  }

  /// Shows the form of [mode]. The terms are asked for when the sign-up
  /// opens, not before: the sign-in does not need them.
  void _switchMode(AuthMode mode) {
    if (_mode == mode) return;
    setState(() => _mode = mode);
    if (mode == AuthMode.register) _registerViewModel.loadTerms();
  }

  /// Goes to the sign-in. After a sign-up it carries the new address over,
  /// so the person does not type it again, and empties the sign-up form.
  void _showLogin() {
    final registeredEmail = _registerViewModel.registeredEmail;
    if (registeredEmail != null) {
      _loginViewModel.emailController.text = registeredEmail;
      _registerViewModel.reset();
    }
    _switchMode(AuthMode.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ResponsiveHelper.isMobile(context)
          ? _buildPhoneLayout(context)
          : _buildWideLayout(context),
    );
  }

  /// Phone: the photo is a strip at the top and the form sits on a sheet
  /// that starts where the strip ends. The whole page scrolls, so a long
  /// form, or the keyboard, can push the photo out and use the full height.
  Widget _buildPhoneLayout(BuildContext context) {
    final headerHeight =
        MediaQuery.sizeOf(context).height * _phoneHeaderFraction;

    return SingleChildScrollView(
      child: Stack(
        children: [
          // The photo goes on a little below the sheet, so it is the photo
          // that shows behind the round corners of the sheet.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: headerHeight + AppSpacing.xl,
            child: const _BrandPhoto(
              brand: 'ECOTUR ASOPRADO',
              brandStyle: AppTextStyles.displaySmall,
              padding: AppSpacing.md,
              bottomInset: AppSpacing.xl,
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: headerHeight),
            child: Material(
              color: AppColors.surface,
              borderRadius: AppRadii.sheet,
              clipBehavior: Clip.antiAlias,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: _buildLogoAndForm(
                    context,
                    logoHeight: _phoneLogoHeight,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// From 600 px on: the photo takes the left half and the form the right
  /// one, at the width of a form.
  Widget _buildWideLayout(BuildContext context) {
    final topInset = math.max(
      AppSpacing.xxl,
      MediaQuery.sizeOf(context).height * _wideTopInsetFraction,
    );

    return Row(
      children: [
        const Expanded(
          child: _BrandPhoto(
            brand: 'ECOTUR\nASOPRADO',
            brandStyle: AppTextStyles.displayLarge,
            padding: AppSpacing.xxl,
          ),
        ),
        Expanded(
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: EdgeInsets.only(top: topInset, bottom: AppSpacing.xl),
                child: _buildLogoAndForm(context, logoHeight: _wideLogoHeight),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The whole logotype and, below it, the selector and the form of the
  /// current mode, or the confirmation of a sign-up.
  Widget _buildLogoAndForm(BuildContext context, {required double logoHeight}) {
    return AppContent.form(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset(
            'assets/images/asoprado_logo.jpeg',
            height: logoHeight,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                SizedBox(height: logoHeight),
          ),
          const SizedBox(height: AppSpacing.xxl),
          ListenableBuilder(
            listenable: _registerViewModel,
            builder: (context, _) => _buildFormArea(context),
          ),
        ],
      ),
    );
  }

  /// The selector, which stays in place, and under it the form that changes
  /// with a short fade and slide, so the change of mode is seen as a change
  /// and not as a jump.
  Widget _buildFormArea(BuildContext context) {
    final registeredEmail = _registerViewModel.registeredEmail;
    final showsConfirmation =
        _mode == AuthMode.register && registeredEmail != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Once the account exists there is nothing left to choose here: the
        // only way on is the button of the confirmation.
        if (!showsConfirmation) ...[
          _AuthTabSwitcher(mode: _mode, onModeSelected: _switchMode),
          const SizedBox(height: AppSpacing.xl),
        ],
        AnimatedSwitcher(
          duration: _formSwitchDuration,
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          // Both forms hang from the top while one replaces the other; the
          // default centres them, and the short one would jump down.
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: Alignment.topCenter,
            children: [...previousChildren, ?currentChild],
          ),
          transitionBuilder: (child, animation) {
            final offsetAnimation = Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation);
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: offsetAnimation, child: child),
            );
          },
          child: switch (_mode) {
            AuthMode.login => _buildLoginForm(
              context,
              key: const ValueKey('login'),
            ),
            AuthMode.register when registeredEmail != null => RegisterSuccess(
              key: const ValueKey('register_success'),
              email: registeredEmail,
              onGoToLogin: _showLogin,
            ),
            AuthMode.register => RegisterForm(
              key: const ValueKey('register'),
              viewModel: _registerViewModel,
              onGoToLogin: _showLogin,
            ),
          },
        ),
      ],
    );
  }

  /// Sign-in form.
  Widget _buildLoginForm(BuildContext context, {required Key key}) {
    return Form(
      key: _loginFormKey,
      child: AutofillGroup(
        child: Column(
          key: key,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Bienvenido de nuevo', style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Ingresa tus datos para acceder a tu cuenta.',
              style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              key: const Key('login_email'),
              label: 'Correo electrónico',
              hint: 'nombre@correo.com',
              icon: Icons.email_outlined,
              controller: _loginViewModel.emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              key: const Key('login_password'),
              label: 'Contraseña',
              icon: Icons.lock_outlined,
              controller: _loginViewModel.passwordController,
              isPassword: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleLoginSubmission(),
              validator: Validators.currentPassword,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton.text(
                label: '¿Olvidaste tu contraseña?',
                onPressed: _handlePassword,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ListenableBuilder(
              listenable: _loginViewModel,
              builder: (context, _) => AppButton.primary(
                key: const Key('login_submit'),
                label: 'Iniciar sesión',
                isLoading: _loginViewModel.isLoading,
                onPressed: _handleLoginSubmission,
                expand: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The photo of the sign-in with the veil of the theme and the brand over
/// it, at the bottom left.
class _BrandPhoto extends StatelessWidget {
  /// The brand as it is written over the photo.
  final String brand;

  /// Type style of the brand; its colour is replaced by the one that reads
  /// over the veil.
  final TextStyle brandStyle;

  /// Space between the brand and the edges of the photo.
  final double padding;

  /// Extra space below the brand, for the strip of photo that a sheet covers.
  final double bottomInset;

  const _BrandPhoto({
    required this.brand,
    required this.brandStyle,
    required this.padding,
    this.bottomInset = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const _CabinPhoto(),
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.photoVeil),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              padding,
              padding,
              padding,
              padding + bottomInset,
            ),
            // The brand shrinks before it would break a word or overflow.
            child: Align(
              alignment: Alignment.bottomLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Text(
                  brand,
                  style: brandStyle.copyWith(color: AppColors.onForest),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shows only the cabin by the water out of `prado_splash.jpeg`.
///
/// The file is a collage of four photos separated by white bands; painted
/// whole it would look like a cut collage. The region is scaled to cover the
/// space it is given. If the file cannot be loaded, plain forest is left.
class _CabinPhoto extends StatelessWidget {
  const _CabinPhoto();

  /// Size of the collage file, in pixels.
  static const Size _collageSize = Size(1200, 800);

  /// Where the cabin photo sits inside the collage, in pixels.
  static const Rect _cabinRegion = Rect.fromLTRB(604, 8, 1192, 540);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.forest,
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: _cabinRegion.width,
          height: _cabinRegion.height,
          // The collage is laid out at its real size and shifted so that
          // only the cabin falls inside this box; the rest is clipped.
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -_cabinRegion.left,
                top: -_cabinRegion.top,
                width: _collageSize.width,
                height: _collageSize.height,
                child: Image.asset(
                  'assets/images/prado_splash.jpeg',
                  fit: BoxFit.fill,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill selector that switches between sign-in and sign-up; [mode] says
/// which pill is the chosen one.
class _AuthTabSwitcher extends StatelessWidget {
  final AuthMode mode;
  final ValueChanged<AuthMode> onModeSelected;

  const _AuthTabSwitcher({required this.mode, required this.onModeSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadii.pill,
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabPill(
              key: const Key('auth_tab_login'),
              label: 'Iniciar sesión',
              isActive: mode == AuthMode.login,
              onTap: () => onModeSelected(AuthMode.login),
            ),
          ),
          Expanded(
            child: _TabPill(
              key: const Key('auth_tab_register'),
              label: 'Registro',
              isActive: mode == AuthMode.register,
              onTap: () => onModeSelected(AuthMode.register),
            ),
          ),
        ],
      ),
    );
  }
}

/// One pill of the selector: filled when chosen, 48 px high, and reachable
/// with the keyboard.
class _TabPill extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabPill({
    super.key,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isActive,
      child: Material(
        color: isActive ? AppColors.info : Colors.transparent,
        borderRadius: AppRadii.pill,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
            child: Align(
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmallStrong.copyWith(
                    color: isActive ? AppColors.onForest : AppColors.inkMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
