import 'package:flutter/material.dart';

/// The "Arrozal" palette: every colour of the client, named by what it is
/// used for and declared once.
///
/// The values and their measured contrast come from the `design-system`
/// skill. A screen never writes a colour by hand: it picks one from here.
class AppColors {
  AppColors._();

  /// Dark background: cover, footer and the veil over photos.
  static const forest = Color(0xFF123524);

  /// Page background.
  static const canvas = Color(0xFFFBFAF6);

  /// Cards, sheets and fields.
  static const surface = Color(0xFFFFFFFF);

  /// Main text.
  static const ink = Color(0xFF16281F);

  /// Supporting text.
  static const inkMuted = Color(0xFF4A5F53);

  /// Background of the primary button, and nothing else.
  static const action = Color(0xFFF26A1B);

  /// Text over [action].
  static const onAction = Color(0xFF1A1206);

  /// Orange when it is text over a light background.
  static const actionText = Color(0xFFB4470B);

  /// Links, the selected element and the focus ring.
  static const info = Color(0xFF1B3FA8);

  /// Background of an informative notice.
  static const infoTint = Color(0xFFDDF1FA);

  /// Available, confirmed, success.
  static const positive = Color(0xFF1F7A3A);

  /// Supporting text over [forest].
  static const onForestMuted = Color(0xFFBFE3C8);

  /// Errors.
  static const danger = Color(0xFFB3261E);

  /// Borders and dividers.
  static const line = Color(0xFFD5DDD6);

  /// Loading placeholders.
  static const skeleton = Color(0xFFDCE3DC);

  /// The shine that crosses a loading placeholder: [skeleton] halfway to
  /// [surface]. Nothing is written over it.
  static const skeletonShine = Color(0xFFEEF1EE);

  /// Background of what cannot be chosen.
  static const disabledFill = Color(0xFFEFF1EC);

  /// Text of what cannot be chosen.
  static const disabledText = Color(0xFF55685C);

  /// Text over [forest], [info], [positive] and [danger]; the lowest of those
  /// four contrasts is 5.4:1.
  static const onForest = Color(0xFFFFFFFF);

  /// Veil of [forest] that rises from the bottom of a photo so the text placed
  /// over it can be read.
  static const photoVeil = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xE6123524), Color(0x00123524)],
  );

  /// Part of the height of [coverVeil], counted from its bottom, that keeps
  /// its full opacity. The text of the cover rests inside that part.
  static const double coverVeilTextFraction = 0.75;

  /// Veil of [forest] behind the text of the cover, and only there: the
  /// photo above it has no veil.
  ///
  /// It rises from the bottom. Up to [coverVeilTextFraction] of its height
  /// it keeps one opacity, 67 %, on which [onForest] text reads at 4.8:1
  /// even over a white photo. From there up it fades to transparent, slowly
  /// at both ends so that no edge shows.
  static const coverVeil = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [
      Color(0xAB123524),
      Color(0xAB123524),
      Color(0x91123524),
      Color(0x56123524),
      Color(0x1A123524),
      Color(0x00123524),
    ],
    stops: [0, coverVeilTextFraction, 0.8125, 0.875, 0.9375, 1],
  );

  /// Where a photo should be and there is none to show: it has no address
  /// or it did not download. The icon over it uses [onForestMuted], 9.6:1.
  static const photoMissing = forest;
}
