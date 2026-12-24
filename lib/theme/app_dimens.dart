import 'package:flutter/widgets.dart';

/// The corner radii of the client. Each one is a complete [BorderRadius], so
/// a screen never builds a radius from a number.
class AppRadii {
  AppRadii._();

  /// Cards and photos.
  static const card = BorderRadius.all(Radius.circular(6));

  /// Fields.
  static const field = BorderRadius.all(Radius.circular(12));

  /// Bottom sheets: only the two top corners are rounded.
  static const sheet = BorderRadius.vertical(top: Radius.circular(24));

  /// Buttons and selectors.
  static const pill = BorderRadius.all(Radius.circular(999));
}

/// The spacing scale of the client. Every gap and padding is one of these.
class AppSpacing {
  AppSpacing._();

  /// 4 px.
  static const double xxs = 4;

  /// 8 px.
  static const double xs = 8;

  /// 12 px.
  static const double sm = 12;

  /// 16 px: side margin of a page on a phone.
  static const double md = 16;

  /// 20 px.
  static const double lg = 20;

  /// 24 px: side margin of a page on a desktop.
  static const double xl = 24;

  /// 32 px.
  static const double xxl = 32;

  /// 48 px: gap between two sections.
  static const double section = 48;

  /// 64 px: gap between two blocks of a page.
  static const double page = 64;
}

/// The sizes that several screens share.
class AppSizes {
  AppSizes._();

  /// Widest the content of a page gets on a desktop.
  static const double contentMaxWidth = 1120;

  /// Widest a form gets.
  static const double formMaxWidth = 480;

  /// Smallest side of anything that can be tapped.
  static const double touchTarget = 48;

  /// Icon next to a short caption.
  static const double iconSmall = 16;

  /// Icon inside a button, a field or a notice.
  static const double icon = 20;

  /// Icon that illustrates an empty state.
  static const double iconLarge = 48;
}
