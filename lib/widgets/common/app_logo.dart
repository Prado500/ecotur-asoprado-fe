import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';

/// The ASOPRADO logo, whole, on a light plate.
///
/// The logo is a JPEG with a white background: straight over the dark green
/// or over the page colour its box would show. The plate gives it a
/// background of its own, so it can go on any of them, and it is never
/// cropped.
class AppLogo extends StatelessWidget {
  /// Creates the logo; [height] is the height of the drawing, without the
  /// plate around it.
  const AppLogo({super.key, required this.height});

  /// Height of the logo itself. The plate adds [platePadding] on every side.
  final double height;

  /// Space between the logo and the edge of its plate.
  static const double platePadding = AppSpacing.xxs;

  static const String _asset = 'assets/images/asoprado_logo.jpeg';

  /// Width over height of the file (920 × 525 px).
  static const double _aspectRatio = 920 / 525;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(platePadding),
        // Both sides are given, so the plate has its size before the file
        // is decoded and nothing around it moves.
        child: Image.asset(
          _asset,
          height: height,
          width: height * _aspectRatio,
          fit: BoxFit.contain,
          semanticLabel: 'ASOPRADO',
        ),
      ),
    );
  }
}
