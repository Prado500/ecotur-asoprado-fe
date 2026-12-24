import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/validators.dart';

/// What a new password must have, shown under its field and ticked off as
/// the user types.
///
/// The person sees the rules before the first key and watches them being met,
/// instead of finding them out as an error when sending the form. Each rule
/// changes its icon as well as its colour, so the colour is not the only
/// signal.
class PasswordRequirements extends StatelessWidget {
  /// Holds the password being typed.
  final TextEditingController controller;

  /// Creates the list for the password that [controller] holds.
  const PasswordRequirements({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Tu contraseña debe tener:',
          style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: AppSpacing.xxs),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          // The rules flow in as many columns as fit and wrap on a narrow
          // phone, so they never overflow.
          builder: (context, value, _) => Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              for (final rule in Validators.passwordRules)
                _Requirement(label: rule.label, isMet: rule.isMet(value.text)),
            ],
          ),
        ),
      ],
    );
  }
}

/// One rule of the list: a circle that becomes a tick once it is met.
class _Requirement extends StatelessWidget {
  final String label;
  final bool isMet;

  const _Requirement({required this.label, required this.isMet});

  @override
  Widget build(BuildContext context) {
    final color = isMet ? AppColors.positive : AppColors.inkMuted;

    return Semantics(
      label: '$label: ${isMet ? 'cumplido' : 'pendiente'}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isMet ? Icons.check_circle_outlined : Icons.circle_outlined,
            size: AppSizes.iconSmall,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.label.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
