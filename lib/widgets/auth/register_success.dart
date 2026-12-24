import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../common/app_button.dart';

/// What the sign-up shows once the account exists: which inbox to check and
/// the way on to the sign-in.
///
/// It takes the place of the form and stays until the person leaves it; a
/// notice that fades would take the address with it.
class RegisterSuccess extends StatelessWidget {
  /// Address the activation link was sent to.
  final String email;

  /// Takes the person to the sign-in.
  final VoidCallback onGoToLogin;

  /// Creates the confirmation of a sign-up made with [email].
  const RegisterSuccess({
    super.key,
    required this.email,
    required this.onGoToLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.mark_email_read_outlined,
            size: AppSizes.iconLarge,
            color: AppColors.positive,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Revisa tu correo', style: AppTextStyles.h1),
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              style: AppTextStyles.body,
              children: [
                const TextSpan(text: 'Te enviamos un enlace a '),
                TextSpan(text: email, style: AppTextStyles.bodyStrong),
                const TextSpan(
                  text:
                      '. Ábrelo para activar tu cuenta y después inicia '
                      'sesión.',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Si no lo encuentras, revisa la carpeta de correo no deseado.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton.primary(
            key: const Key('register_success_login'),
            label: 'Ir a iniciar sesión',
            onPressed: onGoToLogin,
            expand: true,
          ),
        ],
      ),
    );
  }
}
