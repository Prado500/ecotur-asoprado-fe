import 'package:flutter/material.dart';

/// Makes its child grow slightly while the pointer is over it, so that on web
/// and desktop it is clear that it can be clicked.
///
/// The tappable card is the one that uses it: a screen does not wrap its own
/// controls, and a button only changes its tone.
class HoverZoomWrapper extends StatefulWidget {
  /// The control that reacts to the pointer.
  final Widget child;

  /// Wraps [child] with the hover effect.
  const HoverZoomWrapper({super.key, required this.child});

  @override
  State<HoverZoomWrapper> createState() => _HoverZoomWrapperState();
}

class _HoverZoomWrapperState extends State<HoverZoomWrapper> {
  static const double _hoverScale = 1.03;
  static const Duration _duration = Duration(milliseconds: 150);

  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovered ? _hoverScale : 1.0,
        duration: _duration,
        curve: Curves.easeInOut,
        child: widget.child,
      ),
    );
  }
}
