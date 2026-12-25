import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';

/// The arrow that goes back to the previous screen, the same in every bar.
///
/// It has no text, so it carries a tooltip that a screen reader also says.
class AppBackButton extends StatelessWidget {
  /// Creates the back arrow.
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Volver',
      icon: const Icon(Icons.arrow_back_outlined),
      constraints: const BoxConstraints(
        minWidth: AppSizes.touchTarget,
        minHeight: AppSizes.touchTarget,
      ),
      onPressed: () => Navigator.maybePop(context),
    );
  }
}
