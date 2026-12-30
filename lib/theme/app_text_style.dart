import 'package:flutter/material.dart';
import 'app_colors.dart';

/// The type scale of the client: a short list where every size has a role.
///
/// Headings use Bricolage Grotesque (700 and 800) and everything else uses
/// DM Sans (400, 500 and 700). Those are the only families and weights that
/// `pubspec.yaml` bundles, so no style here asks for another one.
class AppTextStyles {
  AppTextStyles._();

  /// Family of the headings.
  static const String headingFamily = 'Bricolage Grotesque';

  /// Family of every other text.
  static const String bodyFamily = 'DM Sans';

  /// Brand over a photo on a desktop.
  static const displayLarge = TextStyle(
    fontFamily: headingFamily,
    fontSize: 64,
    fontWeight: FontWeight.w800,
    height: 1.05,
    color: AppColors.ink,
  );

  /// Brand over a photo on a phone.
  static const displaySmall = TextStyle(
    fontFamily: headingFamily,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.1,
    color: AppColors.ink,
  );

  /// Title centred over the cover photo, from 900 px. It is written in
  /// capitals and in bold: the client bundles no semibold.
  static const coverTitle = TextStyle(
    fontFamily: headingFamily,
    fontSize: 60,
    fontWeight: FontWeight.w700,
    height: 1.1,
    color: AppColors.onScrim,
  );

  /// Title over the cover photo below 900 px. At this size its longest word
  /// fits in one line of a 320 px phone, so no word is ever split.
  static const coverTitleCompact = TextStyle(
    fontFamily: headingFamily,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.1,
    color: AppColors.onScrim,
  );

  /// Title over each photo of the strip under the cover, from 900 px.
  static const stripTitle = TextStyle(
    fontFamily: headingFamily,
    fontSize: 35,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.onScrim,
  );

  /// Title over each photo of the strip below 900 px, where its longest
  /// word fits in one line of a 320 px phone.
  static const stripTitleCompact = TextStyle(
    fontFamily: headingFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.onScrim,
  );

  /// Line in capitals under a title written over a photo, from 900 px. It
  /// is the only text of the client with its letters set apart.
  static const scrimCaption = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 17,
    fontWeight: FontWeight.w500,
    letterSpacing: 3,
    height: 1.4,
    color: AppColors.onScrim,
  );

  /// Line in capitals under a title written over a photo, below 900 px.
  /// Smaller and tighter, so the longer of the two fits in one line of a
  /// 320 px phone.
  static const scrimCaptionCompact = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 2,
    height: 1.4,
    color: AppColors.onScrim,
  );

  /// The word "Ecotur" inside the logo of ASOPRADO.
  ///
  /// Its size is not one of the scale: the logo is composed around this
  /// size and then scaled whole to the height it is given, so the word is
  /// never painted at 150 px. Its line is as tall as its letter and its
  /// letters keep no extra space, so where it sits depends on the font
  /// alone.
  static const logoWord = TextStyle(
    fontFamily: headingFamily,
    fontSize: 150,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    height: 1,
    color: AppColors.logoWord,
  );

  /// Title of a screen.
  static const h1 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.1,
    color: AppColors.ink,
  );

  /// Title of a section.
  static const h2 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.ink,
  );

  /// Title of a card, a dialog or the top bar.
  static const h3 = TextStyle(
    fontFamily: headingFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.ink,
  );

  /// Running text.
  static const body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.ink,
  );

  /// Running text that must stand out, and the label of a button.
  static const bodyStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.5,
    color: AppColors.ink,
  );

  /// Supporting text.
  static const bodySmall = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.ink,
  );

  /// Supporting text that must stand out, and the label of a text button.
  static const bodySmallStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.5,
    color: AppColors.ink,
  );

  /// Label above a field and other short captions.
  static const label = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.5,
    color: AppColors.ink,
  );

  /// Short caption that must stand out.
  static const labelStrong = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.5,
    color: AppColors.ink,
  );
}
