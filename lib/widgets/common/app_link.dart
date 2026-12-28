import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// Words that open something, written as a link: underlined, in the colour
/// of a link, 48 px high and reachable with the keyboard.
///
/// The only underlined link of the client. It goes at the end of a sentence
/// or after a list of labels, where a button would weigh too much. A screen
/// reader announces it as a link.
class AppLink extends StatelessWidget {
  /// Creates a link that reads [label] and runs [onTap].
  const AppLink({super.key, required this.label, required this.onTap});

  /// The words of the link.
  final String label;

  /// What a tap does. With null the link does nothing.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: AppTextStyles.bodySmallStrong.copyWith(
                color: AppColors.info,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.info,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
