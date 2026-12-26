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

  /// Even veil of [forest] laid over a whole photo, under [photoVeil], when
  /// the text over the photo reaches its upper half, where [photoVeil] is
  /// almost gone. On this veil alone, [onForest] text keeps 3.0:1 even over
  /// a white photo; the contrast over a real photo is measured where it is
  /// used.
  static const photoScrim = Color(0x80123524);
}
