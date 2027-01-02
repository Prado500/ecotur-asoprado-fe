import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/responsive_helper.dart';
import '../utils/validators.dart';
import '../view_models/login_viewmodel.dart';
import '../view_models/register_viewmodel.dart';
import '../view_models/verification_viewmodel.dart';
import '../widgets/auth/register_form.dart';
import '../widgets/auth/register_success.dart';
import '../widgets/auth/resend_verification_form.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_logo.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_text_field.dart';

/// The two forms the authentication screen can show.
enum AuthMode {
  /// Sign in with an existing account.
  login,

  /// Create a new account.
  register,
}

/// Sign-in and sign-up in one dialog, painted over the page the person was
/// on. The cross that closes and the selector stay in place; only the form
/// below them changes between the two modes. After a sign-up, the form gives
/// its place to the notice that says which inbox to check.
///
/// From 600 px it is a dialog that hangs near the top of the window, at the
/// width of a form, with the page in view around it. On a phone it takes
/// the whole window, where a dialog would leave no room for the keyboard and
/// almost nothing outside it to tap; there it covers the top bar, so it
/// carries the logo itself, which the dialog leaves to the bar behind it. At
/// both sizes the cross stays in view while the form scrolls, and a line
/// under it shows where the form goes out of sight.
///
/// Closing it is not signing in: the cross, Escape and a tap outside leave
/// the person where they were. Signing in closes it and says so to whoever
/// opened it, which decides what follows; an administrator is taken to the
/// administrator home instead.
class AuthScreen extends StatefulWidget {
  /// Form shown when the screen opens.
  final AuthMode initialMode;

  /// Sends the sign-in and asks for another verification e-mail; a test may
  /// pass its own.
  final AuthService? authService;

  /// Keeps the session after a sign-in; a test may pass its own.
  final SessionService? sessionService;

  /// Loads the two texts of the sign-up and sends it; a test may pass its
  /// own.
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
  /// Height of the logo: the one of the top bar, where its word can be read.
  static const double _logoHeight = 64;

  /// Widest the dialog gets: a form and its side margins.
  static const double _dialogMaxWidth =
      AppSizes.formMaxWidth + AppSpacing.xxl * 2;

  /// Share of the window height left above the dialog. It hangs from there
  /// instead of being centred, so the selector does not move when the short
  /// form gives way to the long one; and the share is small enough for the
  /// button of the sign-in to be in view in the window of a laptop.
  static const double _topInsetFraction = 0.06;

  static const Duration _formSwitchDuration = Duration(milliseconds: 260);

  late AuthMode _mode;
  late final LoginViewModel _loginViewModel;
  late final RegisterViewModel _registerViewModel;
  late final VerificationViewModel _resendViewModel;
  final _loginFormKey = GlobalKey<FormState>();

  /// Whether the form that asks for another verification e-mail is open
  /// under the sign-in.
  bool _showsResend = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;

    final authService = widget.authService ?? AuthService();
    _loginViewModel = LoginViewModel(
      authService,
      widget.sessionService ?? SessionService.shared,
    );
    // Only to ask for another e-mail: the sign-in has no token to send.
    _resendViewModel = VerificationViewModel(authService);

    _registerViewModel = RegisterViewModel(widget.userService ?? UserService());
    if (_mode == AuthMode.register) _registerViewModel.loadTexts();
  }

  @override
  void dispose() {
    _loginViewModel.dispose();
    _registerViewModel.dispose();
    _resendViewModel.dispose();
    super.dispose();
  }

  /// Closes the dialog and leaves the person on the page below it. Whoever
  /// opened it learns from [signedIn] whether a session was opened.
  void _close({bool signedIn = false}) => context.pop(signedIn);

  Future<void> _handleLoginSubmission() async {
    // Enter in the password field also lands here, and it does not know
    // that the button is disabled while the request runs.
    if (_loginViewModel.isLoading) return;
    if (!_loginFormKey.currentState!.validate()) return;
    final role = await _loginViewModel.performLogin();
    if (!mounted || role == null) return;

    final destination = AppRoutes.signInDestination(role);
    if (destination != null) {
      // go() replaces the stack and the address, which may still be the one
      // of the verification link, token included.
      context.go(destination);
    } else {
      _close(signedIn: true);
    }
  }

  /// Opens the page that recovers a password, with the address already typed
  /// here, so the person does not type it again.
  void _handlePassword() {
    context.push(
      AppRoutes.passwordRecovery,
      extra: TypedEmail(_loginViewModel.emailController.text.trim()),
    );
  }

  /// Shows the form of [mode]. The terms and the data policy are asked for
  /// when the sign-up opens, not before: the sign-in does not need them.
  void _switchMode(AuthMode mode) {
    if (_mode == mode) return;
    setState(() => _mode = mode);
    if (mode == AuthMode.register) _registerViewModel.loadTexts();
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
    final isPhone = ResponsiveHelper.isMobile(context);
    final content = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Acceso a tu cuenta',
      child: _buildContent(isPhone: isPhone),
    );

    if (isPhone) {
      return Dialog.fullscreen(child: SafeArea(child: content));
    }

    final topInset = math.max(
      AppSpacing.xl,
      MediaQuery.sizeOf(context).height * _topInsetFraction,
    );

    return Dialog(
      alignment: Alignment.topCenter,
      // Below, the dialog only keeps the margin of the page: a long form
      // takes the height there is.
      insetPadding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        topInset,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      constraints: const BoxConstraints(maxWidth: _dialogMaxWidth),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  /// The cross and, on a phone, the logo, which stay in place over a line,
  /// and under it what scrolls: the selector and the form of the current
  /// mode, or the confirmation of a sign-up.
  Widget _buildContent({required bool isPhone}) {
    final sideInset = isPhone ? AppSpacing.md : AppSpacing.xxl;
    // The cross keeps its own margin around its drawing: the row gives it
    // only what is missing for the drawing to line up with the form.
    final crossInset = isPhone ? AppSpacing.xxs : AppSpacing.lg;

    return Column(
      mainAxisSize: isPhone ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(
            // The plate of the logo is as white as the dialog: the drawing
            // is what lines up with the form.
            left: sideInset - AppLogo.platePadding,
            // Without the logo the row is only as tall as the cross, which
            // goes down to where it stands beside the logo.
            top: isPhone ? AppSpacing.md : AppSpacing.md + AppSpacing.sm,
            right: crossInset,
          ),
          child: Row(
            children: [
              if (isPhone) const AppLogo(height: _logoHeight),
              const Spacer(),
              IconButton(
                key: const Key('login_close'),
                tooltip: 'Cerrar',
                icon: const Icon(Icons.close_outlined),
                color: AppColors.ink,
                constraints: const BoxConstraints(
                  minWidth: AppSizes.touchTarget,
                  minHeight: AppSizes.touchTarget,
                ),
                onPressed: _close,
              ),
            ],
          ),
        ),
        const Divider(),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: sideInset,
              vertical: AppSpacing.xl,
            ),
            child: ListenableBuilder(
              listenable: _registerViewModel,
              builder: (context, _) => _buildFormArea(context),
            ),
          ),
        ),
      ],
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

  /// Sign-in form and, under it, the way to ask for another verification
  /// e-mail, which is always there: an account that is still waiting for
  /// its e-mail cannot sign in.
  Widget _buildLoginForm(BuildContext context, {required Key key}) {
    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Form(
          key: _loginFormKey,
          child: AutofillGroup(
            child: Column(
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
                    key: const Key('login_forgot_password'),
                    label: '¿Olvidaste tu contraseña?',
                    onPressed: _handlePassword,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ListenableBuilder(
                  listenable: _loginViewModel,
                  builder: (context, _) => _buildLoginAction(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: AppButton.text(
            key: const Key('login_resend_toggle'),
            label: '¿No te llegó el correo de verificación?',
            onPressed: () => setState(() => _showsResend = !_showsResend),
          ),
        ),
        if (_showsResend) ...[
          const SizedBox(height: AppSpacing.md),
          ResendVerificationForm(
            viewModel: _resendViewModel,
            // Whoever just tried to sign in already typed the address.
            initialEmail: _loginViewModel.emailController.text.trim(),
          ),
        ],
      ],
    );
  }

  /// The button that signs in and, over it, why the last attempt did not
  /// work: next to the form, where the person is looking.
  Widget _buildLoginAction() {
    final errorMessage = _loginViewModel.errorMessage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null) ...[
          Semantics(
            liveRegion: true,
            child: AppNotice(
              key: const Key('login_error'),
              message: errorMessage,
              type: AppNoticeType.error,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AppButton.primary(
          key: const Key('login_submit'),
          label: 'Iniciar sesión',
          isLoading: _loginViewModel.isLoading,
          onPressed: _handleLoginSubmission,
          expand: true,
        ),
      ],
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
