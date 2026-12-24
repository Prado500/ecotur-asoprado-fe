import 'package:flutter/material.dart';

/// Makes its child grow slightly while the pointer is over it, so that on web
/// and desktop it is clear that it can be clicked.
///
/// The base button and the tappable card are the ones that use it: a screen
/// does not wrap its own controls.
class HoverZoomWrapper extends StatefulWidget {
  /// The control that reacts to the pointer.
  final Widget child;

  /// Whether the effect acts. A disabled control passes false: it neither
  /// grows nor shows the hand cursor.
  final bool enabled;

  /// Wraps [child] with the hover effect.
  const HoverZoomWrapper({super.key, required this.child, this.enabled = true});

  @override
  State<HoverZoomWrapper> createState() => _HoverZoomWrapperState();
}

class _HoverZoomWrapperState extends State<HoverZoomWrapper> {
  static const double _hoverScale = 1.03;
  static const Duration _duration = Duration(milliseconds: 150);

  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isActive = widget.enabled && _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      child: AnimatedScale(
        scale: isActive ? _hoverScale : 1.0,
        duration: _duration,
        curve: Curves.easeInOut,
        child: widget.child,
      ),
    );
  }
}
