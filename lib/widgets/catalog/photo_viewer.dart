import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/responsive_helper.dart';
import '../common/app_photo.dart';

/// The dark frame of the photo viewer: a black background over the whole
/// window, "Cerrar" at the top left and, under that bar, whatever the
/// viewer shows.
///
/// The viewer and the states its page has without a photo (loading, an
/// error, a photo that does not exist) share it, so closing works the same
/// in all of them: with "Cerrar" and with the Escape key.
///
/// The keys act while something inside the frame has the keyboard focus;
/// the frame takes it when it is mounted, so nobody has to click first.
class PhotoViewerFrame extends StatelessWidget {
  /// Creates the frame around [child].
  const PhotoViewerFrame({
    super.key,
    required this.onClose,
    required this.child,
    this.counter,
    this.shortcuts = const {},
  });

  /// Called when the person closes the viewer.
  final VoidCallback onClose;

  /// What goes under the bar.
  final Widget child;

  /// Which photo is on screen ("2 / 5"), centred in the bar; `null` when
  /// there is nothing to count.
  final String? counter;

  /// Keys the frame attends to besides Escape.
  final Map<ShortcutActivator, VoidCallback> shortcuts;

  /// Height of the bar: a control of 48 px and its margins.
  static const double _barHeight = AppSizes.touchTarget + AppSpacing.xs * 2;

  @override
  Widget build(BuildContext context) {
    final counter = this.counter;

    return Material(
      color: AppColors.viewerBackdrop,
      child: SafeArea(
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): onClose,
            ...shortcuts,
          },
          child: Focus(
            autofocus: true,
            child: Column(
              children: [
                SizedBox(
                  height: _barHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: _CloseControl(onClose: onClose),
                        ),
                        if (counter != null)
                          Center(
                            // A screen reader already hears which photo it
                            // is on.
                            child: ExcludeSemantics(
                              child: Text(
                                counter,
                                key: const Key('viewer_counter'),
                                style: AppTextStyles.bodySmallStrong.copyWith(
                                  color: AppColors.onViewer,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Cerrar", with its cross, in the colours that read over black.
class _CloseControl extends StatelessWidget {
  const _CloseControl({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        key: const Key('viewer_close'),
        onTap: onClose,
        customBorder: const StadiumBorder(),
        overlayColor: const WidgetStatePropertyAll(AppColors.viewerOverlay),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.close_outlined,
                  size: AppSizes.icon,
                  color: AppColors.onViewer,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Cerrar',
                  style: AppTextStyles.bodySmallStrong.copyWith(
                    color: AppColors.onViewer,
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

/// The photos of a package, one at a time and large, over black: each one
/// fits what the window leaves, whole, and fits again when the window
/// changes.
///
/// It shows the photo at [index] and tells [onIndexChanged] when the person
/// asks for another one: with the arrow at each side (from 600 px), with
/// the arrow keys or by swiping. It does not change photo by itself: it
/// shows the new one when it is given the new [index]. The first photo has
/// no previous one and the last has no next; a single photo has neither
/// arrows nor counter.
///
/// It knows nothing about packages or addresses: whoever mounts it decides
/// what a change of photo and a close mean.
class PhotoViewer extends StatefulWidget {
  /// Creates a viewer over [photoUrls], which has at least one photo.
  const PhotoViewer({
    super.key,
    required this.photoUrls,
    required this.index,
    required this.onIndexChanged,
    required this.onClose,
  });

  /// Addresses of the photos, in the order they are shown.
  final List<String> photoUrls;

  /// Position, from 0, of the photo on screen.
  final int index;

  /// Called with the position of the photo the person asks for.
  final ValueChanged<int> onIndexChanged;

  /// Called when the person closes the viewer.
  final VoidCallback onClose;

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  /// How long the slide to the photo next to the one on screen takes. It
  /// shows which way the person moved.
  static const Duration _slideDuration = Duration(milliseconds: 250);

  /// Width kept at each side of the photo for its arrow.
  static const double _arrowSlotWidth =
      AppSizes.touchTarget + AppSpacing.xs * 2;

  late final PageController _controller = PageController(
    initialPage: widget.index,
  );

  @override
  void didUpdateWidget(PhotoViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index || !_controller.hasClients) return;

    // A swipe has already brought the photo: there is nothing to move.
    final shown = _controller.page?.round();
    if (shown == widget.index) return;

    // The photo next to the one on screen slides in; any other is shown at
    // once, and so is every one when the system asks for less motion.
    final isNeighbour = shown != null && (widget.index - shown).abs() == 1;
    if (isNeighbour && !MediaQuery.disableAnimationsOf(context)) {
      _controller.animateToPage(
        widget.index,
        duration: _slideDuration,
        curve: Curves.easeInOut,
      );
    } else {
      _controller.jumpToPage(widget.index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Asks for the photo at [index], unless there is none there.
  void _ask(int index) {
    if (index < 0 || index >= widget.photoUrls.length) return;
    widget.onIndexChanged(index);
  }

  @override
  Widget build(BuildContext context) {
    final photoCount = widget.photoUrls.length;
    final hasSeveral = photoCount > 1;
    // On a phone the photo takes the whole width and is passed by swiping.
    final showsArrows = hasSeveral && !ResponsiveHelper.isMobile(context);

    return PhotoViewerFrame(
      onClose: widget.onClose,
      counter: hasSeveral ? '${widget.index + 1} / $photoCount' : null,
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _ask(widget.index - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _ask(widget.index + 1),
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          children: [
            if (showsArrows)
              SizedBox(
                width: _arrowSlotWidth,
                child: widget.index > 0
                    ? _Arrow(
                        key: const Key('viewer_previous'),
                        tooltip: 'Foto anterior',
                        icon: Icons.chevron_left_outlined,
                        onPressed: () => _ask(widget.index - 1),
                      )
                    : null,
              ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: photoCount,
                // A swipe that brings another photo is the person asking
                // for it; a move this widget made brings the one it was
                // given.
                onPageChanged: (index) {
                  if (index != widget.index) _ask(index);
                },
                itemBuilder: (context, index) => Semantics(
                  label: 'Foto ${index + 1} de $photoCount',
                  image: true,
                  child: AppPhoto(
                    url: widget.photoUrls[index],
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            if (showsArrows)
              SizedBox(
                width: _arrowSlotWidth,
                child: widget.index < photoCount - 1
                    ? _Arrow(
                        key: const Key('viewer_next'),
                        tooltip: 'Foto siguiente',
                        icon: Icons.chevron_right_outlined,
                        onPressed: () => _ask(widget.index + 1),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// One of the two arrows of the viewer, in the colours that read over
/// black. Its tooltip is also what a screen reader says.
class _Arrow extends StatelessWidget {
  const _Arrow({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon),
        color: AppColors.onViewer,
        hoverColor: AppColors.viewerOverlay,
        focusColor: AppColors.viewerOverlay,
        highlightColor: AppColors.viewerOverlay,
        constraints: const BoxConstraints(
          minWidth: AppSizes.touchTarget,
          minHeight: AppSizes.touchTarget,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
