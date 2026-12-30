import 'package:flutter/material.dart';

/// The "Arrozal" palette: every colour of the client, named by what it is
/// used for and declared once.
///
/// The values and their measured contrast come from the `design-system`
/// skill. A screen never writes a colour by hand: it picks one from here.
class AppColors {
  AppColors._();

  /// Dark background: the footer, and what stands behind a photo or in its
  /// place.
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

  /// The tone a link over [forest] takes under the pointer, with the
  /// keyboard focus and while it is pressed: [onForest] at 20 %. The tone
  /// Material gives by default is a dark one, which the green hides. Over
  /// [forest] it tells itself apart at 1.9:1, and [onForest] text over it
  /// stays at 7.2:1.
  static const forestOverlay = Color(0x33FFFFFF);

  /// Veil over the page that stays below the sign-in while it is open:
  /// black at 54 %, the one Material puts behind any dialog, so every dialog
  /// of the client dims the page alike. Nothing is written over it.
  static const dialogScrim = Color(0x8A000000);

  /// Even black veil over the whole cover photo, at 54 %, so the text
  /// centred on it can be read.
  ///
  /// It is not part of the "Arrozal" palette: David chose it at the visual
  /// stop of the package page. [onScrim] text reads over it at 4.6:1 even
  /// where the photo is white. Lowering it is changing this one number: at
  /// 40 % (`0x66000000`) white text over a white photo falls to 2.9:1, so
  /// then it is this photo that keeps the text readable, not the veil.
  static const coverScrim = Color(0x8A000000);

  /// Even black veil over each photo of the strip under the cover, at 54 %.
  ///
  /// A value of its own, apart from [coverScrim]: the photos of the strip
  /// come from the API and can be anything, so this one stays where
  /// [onScrim] text reads at 4.6:1 over a white photo, also if the veil of
  /// the cover is lowered.
  static const stripScrim = Color(0x8A000000);

  /// Text and icons over [coverScrim] and [stripScrim].
  static const onScrim = Color(0xFFFFFFFF);

  /// The word "Ecotur" inside the logo of ASOPRADO: the green of the field
  /// the logo draws, so the word reads as part of it.
  ///
  /// It is not part of the "Arrozal" palette: David chose it at the visual
  /// stop of the frame. Over the white of the logo it reads at 3.9:1, below
  /// the 4.5:1 asked of running text: it is the word of a logotype, and no
  /// other text uses this colour.
  static const logoWord = Color(0xFF009614);

  /// Where a photo should be and there is none to show: it has no address
  /// or it did not download. The icon over it uses [onForestMuted], 9.6:1.
  static const photoMissing = forest;

  /// Background of the photo viewer: black, so nothing but the photo asks
  /// to be looked at.
  ///
  /// Like the two veils, it is not part of the "Arrozal" palette: David
  /// chose it at the visual stop of the package page.
  static const viewerBackdrop = Color(0xFF000000);

  /// Text and icons over [viewerBackdrop], 21:1.
  static const onViewer = Color(0xFFFFFFFF);

  /// The tone a control of the viewer takes under the pointer, with the
  /// keyboard focus and while it is pressed: [onViewer] at 20 %. The tone
  /// Material gives by default is a dark one, which black hides. Over
  /// [viewerBackdrop] it tells itself apart at 1.7:1, and [onViewer] text
  /// over it stays at 12.6:1.
  static const viewerOverlay = Color(0x33FFFFFF);
}
