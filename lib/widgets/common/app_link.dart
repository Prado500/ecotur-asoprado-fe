import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// Words that open something, written as a link: underlined, in the colour
/// of a link, 48 px high and reachable with the keyboard.
///
/// The only underlined link of the client. It goes at the end of a sentence
/// or after a list of labels, where a button would weigh too much, and on
/// an address or a phone that can be written to or called. A screen reader
/// announces it as a link.
class AppLink extends StatelessWidget {
  /// Creates a link that reads [label] and runs [onTap], for a light
  /// background.
  const AppLink({super.key, required this.label, required this.onTap})
    : _isOnForest = false;

  /// Creates the link that goes over the dark green of the foot.
  ///
  /// The blue of a link cannot be read there (1.5:1), so it takes the
  /// colour of the text around it, and its weight, for the data of the foot
  /// to keep their width: the underline is what says it is a link. Under
  /// the pointer, with the focus and while pressed it takes a light tone,
  /// because the dark one Material gives by default is lost on the green.
  const AppLink.onForest({super.key, required this.label, required this.onTap})
    : _isOnForest = true;

  /// The words of the link.
  final String label;

  /// What a tap does. With null the link does nothing.
  final VoidCallback? onTap;

  final bool _isOnForest;

  @override
  Widget build(BuildContext context) {
    final style = _isOnForest
        ? AppTextStyles.bodySmall.copyWith(
            color: AppColors.onForest,
            decorationColor: AppColors.onForest,
          )
        : AppTextStyles.bodySmallStrong.copyWith(
            color: AppColors.info,
            decorationColor: AppColors.info,
          );

    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        overlayColor: _isOnForest
            ? const WidgetStatePropertyAll(AppColors.forestOverlay)
            : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: style.copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ),
      ),
    );
  }
}
