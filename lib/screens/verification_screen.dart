import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/ui_helpers.dart';
import '../view_models/verification_viewmodel.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';

/// Where the link of the verification e-mail lands: one card that asks the
/// person to confirm the address and, once the API accepts the token, says
/// that the account is active and leads to the sign-in.
///
/// It only paints: [VerificationViewModel] holds the token and sends it.
class VerificationScreen extends StatefulWidget {
  /// Token that came in the link of the e-mail.
  final String token;

  /// Sends the token to the API; a test may pass its own.
  final AuthService? authService;

  /// Creates the screen for [token]; a test may pass its own [authService].
  const VerificationScreen({super.key, required this.token, this.authService});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  late final VerificationViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VerificationViewModel(
      widget.authService ?? AuthService(),
      widget.token,
    );
    _viewModel.addListener(_onViewModelChange);
  }

  void _onViewModelChange() {
    if (_viewModel.errorMessage != null) {
      UIHelpers.showSnackBar(context, _viewModel.errorMessage!, isError: true);
      _viewModel.clearError();
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChange);
    _viewModel.dispose();
    super.dispose();
  }

  /// Leaves with go(), which replaces the stack and the address: the token
  /// of the link does not stay in the address bar.
  void _goToLogin() {
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: AppContent.form(
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ListenableBuilder(
                  listenable: _viewModel,
                  builder: (context, _) => _viewModel.isSuccess
                      ? _VerificationStep(
                          icon: Icons.check_circle_outlined,
                          iconColor: AppColors.positive,
                          title: '¡Cuenta activada!',
                          message:
                              'Tu correo quedó verificado. Ya puedes iniciar '
                              'sesión.',
                          action: AppButton.primary(
                            label: 'Ir al inicio de sesión',
                            expand: true,
                            onPressed: _goToLogin,
                          ),
                        )
                      : _VerificationStep(
                          icon: Icons.mark_email_read_outlined,
                          iconColor: AppColors.info,
                          title: 'Verificación de seguridad',
                          message:
                              'Estás a un paso de activar tu cuenta en Ecotur '
                              'ASOPRADO. Toca el botón para confirmar tu '
                              'correo.',
                          action: AppButton.primary(
                            key: const Key('verification_submit'),
                            label: 'Verificar mi cuenta',
                            expand: true,
                            isLoading: _viewModel.isLoading,
                            onPressed: _viewModel.performVerification,
                          ),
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

/// What the card shows in each of its two moments: an icon, a title, a
/// sentence and the only button.
class _VerificationStep extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final Widget action;

  const _VerificationStep({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.iconLarge, color: iconColor),
        const SizedBox(height: AppSpacing.md),
        Text(
          title,
          key: const Key('verification_title'),
          textAlign: TextAlign.center,
          style: AppTextStyles.h2,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
        action,
      ],
    );
  }
}
