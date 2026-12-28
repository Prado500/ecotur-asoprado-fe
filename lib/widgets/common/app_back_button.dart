import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

/// The arrow that goes back, the same wherever the client has one.
///
/// It has no text, so it carries a tooltip that a screen reader also says.
class AppBackButton extends StatelessWidget {
  /// Creates the back arrow. Without [onPressed] it closes the screen it is
  /// on, which is what a screen stacked over another one needs.
  const AppBackButton({super.key, this.onPressed, this.overPhoto = false});

  /// Where the arrow leads. A page with an address of its own passes it, to
  /// go to its parent page instead of to the last one visited.
  final VoidCallback? onPressed;

  /// Whether the arrow stands over a photo. It then goes on a plate of
  /// [AppColors.surface], so it reads whatever the photo shows.
  final bool overPhoto;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Volver',
      icon: const Icon(Icons.arrow_back_outlined),
      constraints: const BoxConstraints(
        minWidth: AppSizes.touchTarget,
        minHeight: AppSizes.touchTarget,
      ),
      style: overPhoto
          ? IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.ink,
            )
          : null,
      onPressed: onPressed ?? () => Navigator.maybePop(context),
    );
  }
}
