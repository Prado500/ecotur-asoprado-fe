import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';

/// One destination of an [AppNavBar].
class AppNavItem {
  /// Icon of the destination.
  final IconData icon;

  /// Name of the destination, written under the icon.
  final String label;

  /// What a tap does. With null the destination is painted and does nothing.
  final VoidCallback? onTap;

  /// Describes a destination of the bar.
  const AppNavItem({required this.icon, required this.label, this.onTap});
}

/// The bar at the bottom of a screen that moves between the main sections.
///
/// It only paints: each bar of the client (the tourist's, the administrator's)
/// keeps its own destinations and says which one is the current one. The
/// current destination is told by its colour and by the weight of its label,
/// so the colour is not the only signal.
class AppNavBar extends StatelessWidget {
  /// The destinations, from left to right.
  final List<AppNavItem> items;

  /// Position in [items] of the section the user is in.
  final int currentIndex;

  /// Creates a bar with [items] and marks the one at [currentIndex].
  const AppNavBar({super.key, required this.items, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        // On a wide window the destinations stay together in the middle
        // instead of drifting apart from edge to edge.
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
            child: Row(
              children: [
                for (final (index, item) in items.indexed)
                  Expanded(
                    child: _NavDestination(
                      item: item,
                      isCurrent: index == currentIndex,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One destination: its icon over its label, at least 48 px tall.
class _NavDestination extends StatelessWidget {
  final AppNavItem item;
  final bool isCurrent;

  const _NavDestination({required this.item, required this.isCurrent});

  @override
  Widget build(BuildContext context) {
    final color = isCurrent ? AppColors.info : AppColors.inkMuted;
    final labelStyle = isCurrent
        ? AppTextStyles.labelStrong
        : AppTextStyles.label;

    return Semantics(
      button: true,
      selected: isCurrent,
      child: InkWell(
        onTap: item.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxs,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, color: color),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
