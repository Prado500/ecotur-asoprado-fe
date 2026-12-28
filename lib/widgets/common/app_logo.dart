import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/responsive_helper.dart';

/// The ASOPRADO logo, whole, and the name of the client, "Ecotur
/// ASOPRADO", on one light plate.
///
/// The logo is a JPEG with a white background: straight over the dark green
/// or over the page colour its box would show. The plate gives it a
/// background of its own, so it can go on any of them, and it is never
/// cropped. The name is text, not a drawing: no new logo is made.
///
/// From 900 px the name goes beside the logo. Below, it goes under it in a
/// smaller letter, so the plate stays narrow enough for the bar of a phone.
class AppLogo extends StatelessWidget {
  /// Creates the logo; [height] is the height of the drawing, without the
  /// name or the plate around it.
  const AppLogo({super.key, required this.height});

  /// Height of the logo itself. The plate adds [platePadding] on every side
  /// and, below 900 px, the line of the name.
  final double height;

  /// Space between the logo and the edge of its plate.
  static const double platePadding = AppSpacing.xxs;

  /// What the client is called. A screen reader hears it once, for the
  /// drawing and the words together.
  static const String _name = 'Ecotur ASOPRADO';

  static const String _asset = 'assets/images/asoprado_logo.jpeg';

  /// Width over height of the file (920 × 525 px).
  static const double _aspectRatio = 920 / 525;

  /// Space between the logo and the name when they go side by side.
  static const double _gapBeside = AppSpacing.sm;

  /// Space between the logo and the name when the name goes under it.
  static const double _gapBelow = AppSpacing.xxs;

  /// Space after the name when it goes beside the logo. The drawing brings
  /// its own white margin; the words would touch the edge of the plate.
  static const double _gapAfterName = AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isDesktop(context);

    return Semantics(
      label: _name,
      image: true,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadii.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(platePadding),
            child: Flex(
              direction: isWide ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Both sides are given, so the plate has its size before
                // the file is decoded and nothing around it moves.
                Image.asset(
                  _asset,
                  height: height,
                  width: height * _aspectRatio,
                  fit: BoxFit.contain,
                ),
                SizedBox.square(dimension: isWide ? _gapBeside : _gapBelow),
                Text(
                  _name,
                  maxLines: 1,
                  softWrap: false,
                  // The name is part of the logo: like the drawing, it
                  // keeps its size when the system asks for larger text,
                  // so the plate never pushes the rest of the bar out.
                  textScaler: TextScaler.noScaling,
                  style: isWide ? AppTextStyles.h3 : AppTextStyles.brandCompact,
                ),
                if (isWide) const SizedBox(width: _gapAfterName),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
