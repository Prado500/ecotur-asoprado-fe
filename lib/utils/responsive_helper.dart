import 'package:flutter/material.dart';

/// Tells a screen which of its two layouts to paint, from the window width.
class ResponsiveHelper {
  /// Width below which the window is treated as a phone.
  static const double mobileLimit = 600;

  /// Width from which the window is treated as a desktop.
  static const double desktopLimit = 900;

  /// Whether the window is as narrow as a phone (less than [mobileLimit]).
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileLimit;

  /// Whether the window is as wide as a desktop ([desktopLimit] or more).
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopLimit;
}
