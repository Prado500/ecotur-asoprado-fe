import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../../utils/responsive_helper.dart';

/// Centres the content of a page and keeps it from stretching on a desktop.
///
/// The content takes all the width up to [maxWidth], and keeps a side margin
/// from the edges of the window: narrow on a phone, wider from there on.
class AppContent extends StatelessWidget {
  /// What the page shows.
  final Widget child;

  /// Widest the [child] gets.
  final double maxWidth;

  /// Content of a page: up to 1120 px wide.
  const AppContent({super.key, required this.child})
    : maxWidth = AppSizes.contentMaxWidth;

  /// Content of a form, a notice or a single card: up to 480 px wide.
  const AppContent.form({super.key, required this.child})
    : maxWidth = AppSizes.formMaxWidth;

  @override
  Widget build(BuildContext context) {
    final margin = ResponsiveHelper.isMobile(context)
        ? AppSpacing.md
        : AppSpacing.xl;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: margin),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
