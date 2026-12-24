import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import 'hover_zoom_wrapper.dart';

/// The only card of the client: a white surface with a thin border, the card
/// radius and no shadow.
///
/// With [onTap] the whole card is a control: it reacts to the pointer and can
/// be reached and activated with the keyboard.
class AppCard extends StatelessWidget {
  /// What the card holds.
  final Widget child;

  /// What a tap on the card does. With null the card is only a container.
  final VoidCallback? onTap;

  /// Space between the border and the [child]. A card that starts with a
  /// photo passes [EdgeInsets.zero] so the photo reaches the border.
  final EdgeInsetsGeometry padding;

  /// Creates a card around [child].
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);

    final card = Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadii.card,
        side: BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );

    return onTap == null ? card : HoverZoomWrapper(child: card);
  }
}
