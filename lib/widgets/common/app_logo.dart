import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// The logo of the client, one piece that reads "Ecotur ASOPRADO": the
/// ASOPRADO logo, whole and untouched, with the word "Ecotur" inside it, in
/// the white gap it leaves over "SOPRADO".
///
/// The word is text, not part of an image: it comes from the heading font
/// and from the theme, so it stays sharp at any size and no new file has to
/// be drawn or kept. The piece is the same at every width.
///
/// The logo is a JPEG with a white background: straight over the dark green
/// or over the page colour its box would show. The plate gives it a
/// background of its own, so it can go on any of them, and it is never
/// cropped.
class AppLogo extends StatelessWidget {
  /// Creates the logo; [height] is the height of the drawing, without the
  /// plate around it.
  const AppLogo({super.key, required this.height});

  /// Height of the logo itself. The plate adds [platePadding] on every
  /// side, and the word grows and shrinks with it.
  final double height;

  /// Space between the logo and the edge of its plate.
  static const double platePadding = AppSpacing.xxs;

  /// What the client is called. A screen reader hears it once, for the
  /// drawing and the word together.
  static const String _name = 'Ecotur ASOPRADO';

  /// The word the client adds to the logo of ASOPRADO.
  static const String _word = 'Ecotur';

  static const String _asset = 'assets/images/asoprado_logo.jpeg';

  /// Width over height of the file (920 × 525 px).
  static const double _aspectRatio = 920 / 525;

  /// Where the word ends, as a part of the width of the logo: where
  /// "ASOPRADO" ends under it.
  static const double _wordRightFraction = 0.961;

  /// Where the letters of the word sit, as a part of the height of the
  /// logo, from its top.
  static const double _wordBaselineFraction = 0.556;

  /// Font size of the word, as a part of the height of the logo.
  static const double _wordSizeFraction = 0.286;

  @override
  Widget build(BuildContext context) {
    // The piece is composed at the one size where the word has the font
    // size the theme gives it, and then scaled whole to [height]. So the
    // word follows the logo at any height and no size is written here.
    final fullHeight = AppTextStyles.logoWord.fontSize! / _wordSizeFraction;
    final fullWidth = fullHeight * _aspectRatio;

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
            // Both sides are given, so the plate has its size before the
            // file is decoded and nothing around it moves.
            child: SizedBox(
              height: height,
              width: height * _aspectRatio,
              child: FittedBox(
                child: SizedBox(
                  height: fullHeight,
                  width: fullWidth,
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: Image(
                          image: AssetImage(_asset),
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: fullWidth * (1 - _wordRightFraction),
                        child: Baseline(
                          baseline: fullHeight * _wordBaselineFraction,
                          baselineType: TextBaseline.alphabetic,
                          child: const Text(
                            _word,
                            maxLines: 1,
                            softWrap: false,
                            // The word is part of the logo: like the
                            // drawing, it keeps its size when the system
                            // asks for larger text, so it never leaves its
                            // gap and the plate never pushes the rest of
                            // the bar out.
                            textScaler: TextScaler.noScaling,
                            style: AppTextStyles.logoWord,
                          ),
                        ),
                      ),
                    ],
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
