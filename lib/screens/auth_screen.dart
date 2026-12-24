import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/responsive_helper.dart';
import '../utils/ui_helpers.dart';
import '../view_models/login_viewmodel.dart';
import '../view_models/register_viewmodel.dart';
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

/// Sign-in and sign-up in one screen. The photo and the logotype stay in
/// place; only the form changes between the two modes.
///
/// On a phone the photo is a strip at the top and the form sits on a sheet
/// below it; from 600 px on, the photo takes the left half and the form the
/// right one.
class AuthScreen extends StatefulWidget {
  /// Form shown when the screen opens.
  final AuthMode initialMode;

  /// Sends the sign-in; a test may pass its own.
  final AuthService? authService;

  /// Keeps the session after a sign-in; a test may pass its own.
  final SessionService? sessionService;

  /// Sends the sign-up; a test may pass its own.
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

  /// Height of the logotype above the form; it is shown whole.
  static const double _logoHeight = 96;

  late AuthMode _mode;
  late final LoginViewModel _loginViewModel;
  late final RegisterViewModel _registerViewModel;
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;

    _loginViewModel = LoginViewModel(
      widget.authService ?? AuthService(),
      widget.sessionService ?? SessionService(),
    )..addListener(_onLoginViewModelChange);

    _registerViewModel = RegisterViewModel(widget.userService ?? UserService())
      ..addListener(_onRegisterViewModelChange);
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

  void _onRegisterViewModelChange() {
    if (_registerViewModel.errorMessage != null) {
      UIHelpers.showSnackBar(
        context,
        _registerViewModel.errorMessage!,
        isError: true,
      );
      _registerViewModel.clearError();
    }
    if (_registerViewModel.isSuccess) {
      UIHelpers.showSnackBar(
        context,
        '¡Cuenta creada! Revisa tu correo electrónico e inicia sesión.',
        isError: false,
      );

      _registerViewModel.clearForm();

      setState(() => _mode = AuthMode.login);
    }
  }

  @override
  void dispose() {
    _loginViewModel.removeListener(_onLoginViewModelChange);
    _loginViewModel.dispose();
    _registerViewModel.removeListener(_onRegisterViewModelChange);
    _registerViewModel.dispose();
    super.dispose();
  }

  void _handleLoginSubmission() async {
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

  void _handleRegisterSubmission() {
    if (!_registerFormKey.currentState!.validate()) return;
    _registerViewModel.performRegister();
  }

  void _switchMode(AuthMode mode) {
    if (_mode == mode) return;
    setState(() => _mode = mode);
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
  /// that starts where the strip ends.
  Widget _buildPhoneLayout(BuildContext context) {
    final headerHeight =
        MediaQuery.sizeOf(context).height * _phoneHeaderFraction;

    return Stack(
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
        Positioned.fill(
          top: headerHeight,
          child: Material(
            color: AppColors.surface,
            borderRadius: AppRadii.sheet,
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: _buildLogoAndForm(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// From 600 px on: the photo takes the left half and the form the right
  /// one, at the width of a form.
  Widget _buildWideLayout(BuildContext context) {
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
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: _buildLogoAndForm(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The whole logotype and, below it, the form of the current mode.
  Widget _buildLogoAndForm(BuildContext context) {
    return AppContent.form(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset(
            'assets/images/asoprado_logo.jpeg',
            height: _logoHeight,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox(height: _logoHeight),
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildAnimatedFormBody(context),
        ],
      ),
    );
  }

  /// Swaps the two forms with a short fade and slide, so the change of mode
  /// is seen as a change and not as a jump.
  Widget _buildAnimatedFormBody(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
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
      child: _mode == AuthMode.login
          ? _buildLoginForm(context, key: const ValueKey('login'))
          : _buildRegisterForm(context, key: const ValueKey('register')),
    );
  }

  /// Sign-in form.
  Widget _buildLoginForm(BuildContext context, {required Key key}) {
    return Form(
      key: _loginFormKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        key: key,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AuthTabSwitcher(mode: AuthMode.login, onModeSelected: _switchMode),
          const SizedBox(height: AppSpacing.xl),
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
            hint: 'correo@gmail.com',
            icon: Icons.email_outlined,
            controller: _loginViewModel.emailController,
            keyboardType: TextInputType.emailAddress,
            validator: _Validators.email,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            key: const Key('login_password'),
            label: 'Contraseña',
            hint: '......',
            icon: Icons.lock_outlined,
            controller: _loginViewModel.passwordController,
            isPassword: true,
            validator: (val) => val == null || val.isEmpty ? 'Requerido' : null,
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
    );
  }

  /// Sign-up form.
  Widget _buildRegisterForm(BuildContext context, {required Key key}) {
    return Form(
      key: _registerFormKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        key: key,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AuthTabSwitcher(
            mode: AuthMode.register,
            onModeSelected: _switchMode,
          ),
          const SizedBox(height: AppSpacing.xl),
          const Text('Crea tu cuenta', style: AppTextStyles.h1),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Regístrate para empezar a explorar Prado-Tolima',
            style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            label: 'Nombres',
            hint: 'Ej. Juan',
            icon: Icons.person_outlined,
            controller: _registerViewModel.firstNameController,
            validator: _Validators.name,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Apellidos',
            hint: 'Ej. Pérez',
            icon: Icons.person_outlined,
            controller: _registerViewModel.lastNameController,
            validator: _Validators.name,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Cédula de ciudadanía',
            hint: 'Ej. 1234567901',
            icon: Icons.badge_outlined,
            controller: _registerViewModel.cedulaController,
            keyboardType: TextInputType.number,
            validator: _Validators.cedula,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Teléfono',
            hint: 'Ej. 3115673216',
            icon: Icons.phone_outlined,
            controller: _registerViewModel.phoneController,
            keyboardType: TextInputType.phone,
            validator: _Validators.phone,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Correo electrónico',
            hint: 'tu@gmail.com',
            icon: Icons.email_outlined,
            controller: _registerViewModel.emailController,
            keyboardType: TextInputType.emailAddress,
            validator: _Validators.email,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Contraseña',
            hint: 'Crea una contraseña',
            icon: Icons.lock_outlined,
            controller: _registerViewModel.passwordController,
            isPassword: true,
            validator: _Validators.password,
          ),
          const SizedBox(height: AppSpacing.xs),
          ListenableBuilder(
            listenable: _registerViewModel,
            builder: (context, child) {
              return Row(
                children: [
                  // The checkbox keeps the 48 px tap target that Material
                  // gives it: nothing shrinks it here.
                  Checkbox(
                    value: _registerViewModel.dataConsent,
                    onChanged: (value) =>
                        _registerViewModel.setDataConsent(value ?? false),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Acepto la política de privacidad y el tratamiento de mis datos personales.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          ListenableBuilder(
            listenable: _registerViewModel,
            builder: (context, _) => AppButton.primary(
              label: 'Crear mi cuenta',
              isLoading: _registerViewModel.isLoading,
              onPressed: _handleRegisterSubmission,
              expand: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rules of the sign-in and sign-up fields.
class _Validators {
  static final _nameRegex = RegExp(
    r'^[A-Za-zÁÉÍÓÚáéíóúÜüÑñ]+(?:\s[A-Za-zÁÉÍÓÚáéíóúÜüÑñ]+)*$',
  );
  static final _cedulaRegex = RegExp(r'^\d{6,10}$');
  static final _phoneRegex = RegExp(r'^3\d{9}$');
  static final _emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  static String? name(String? val) {
    if (val == null || val.trim().isEmpty) return 'Requerido';
    if (val.trim().length < 2) return 'Mínimo 2 letras';
    if (!_nameRegex.hasMatch(val.trim())) return 'Solo letras';
    return null;
  }

  static String? cedula(String? val) {
    if (val == null || val.trim().isEmpty) return 'Requerido';
    if (!_cedulaRegex.hasMatch(val.trim())) {
      return 'Solo numérico (6 a 10 dígitos)';
    }
    return null;
  }

  static String? phone(String? val) {
    if (val == null || val.trim().isEmpty) return 'Requerido';
    if (!_phoneRegex.hasMatch(val.trim())) {
      return 'Debe iniciar con 3 y tener 10 dígitos';
    }
    return null;
  }

  static String? email(String? val) {
    if (val == null || val.trim().isEmpty) return 'Requerido';
    if (!_emailRegex.hasMatch(val.trim())) return 'Correo inválido';
    return null;
  }

  static String? password(String? val) {
    if (val == null || val.length < 8) return 'Mínimo 8 caracteres';
    if (!val.contains(RegExp(r'[A-Z]'))) {
      return 'Debe tener al menos una mayúscula';
    }
    if (!val.contains(RegExp(r'[a-z]'))) {
      return 'Debe tener al menos una minúscula';
    }
    if (!val.contains(RegExp(r'[0-9]'))) return 'Debe tener al menos un número';
    return null;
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

/// Pill selector that switches between sign-in and sign-up. Each form paints
/// its own, with [mode] saying which pill is the chosen one.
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
