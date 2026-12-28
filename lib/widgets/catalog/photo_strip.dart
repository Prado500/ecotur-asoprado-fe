import 'dart:async';

import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/responsive_helper.dart';
import '../common/app_content.dart';
import '../common/app_photo.dart';
import '../common/app_skeleton.dart';

/// A strip of photos from edge to edge, under the cover: one photo at a
/// time, with the same two lines written over each, that gives way to the
/// next one by sliding to the left.
///
/// It only paints what it is given: which photos go in it is decided by
/// whoever builds it. It leads nowhere and has no button.
///
/// The photos change by themselves every [interval]; after the last one
/// the first comes back. They stop changing under the pointer, when the
/// person pauses them with the control in the corner, when the system asks
/// for less motion and while another page or a dialog is on top of this
/// one. With a single photo nothing moves and there is no control.
///
/// The change is driven by a timer, not by an animation that repeats: no
/// frame is asked for between two changes, so a widget test that waits for
/// the page to settle still finishes.
class PhotoStrip extends StatefulWidget {
  /// Creates the strip over [photoUrls], in that order.
  const PhotoStrip({super.key, required this.photoUrls});

  /// Addresses of the photos, in the order in which they are shown.
  final List<String> photoUrls;

  /// How long each photo stays before the next one comes.
  static const Duration interval = Duration(seconds: 5);

  /// How long one photo takes to slide out and the next one in.
  static const Duration slideDuration = Duration(milliseconds: 500);

  static const double _height = 400;
  static const double _heightCompact = 280;

  /// Height of the strip in the window of [context]: 400 px from 900 px of
  /// width and 280 px below, where the letters are smaller too.
  static double heightOf(BuildContext context) =>
      ResponsiveHelper.isDesktop(context) ? _height : _heightCompact;

  @override
  State<PhotoStrip> createState() => _PhotoStripState();
}

class _PhotoStripState extends State<PhotoStrip> {
  static const String _title = 'DISFRUTA NUEVAS EXPERIENCIAS';
  static const String _caption = 'QUE ASOPRADO TIENE PARA TI';
  static const String _pauseLabel = 'Pausar las fotos';
  static const String _resumeLabel = 'Reanudar las fotos';

  final PageController _pages = PageController();

  /// Brings the next photo every [PhotoStrip.interval]; null while the
  /// strip rests.
  Timer? _timer;

  /// Whether the person stopped the strip with its control.
  bool _isPaused = false;

  /// Whether a pointer is over the strip.
  bool _isHovered = false;

  /// Whether the system asks for less motion.
  bool _reduceMotion = false;

  /// Whether the page that holds the strip is the one on top.
  bool _isOnTop = true;

  bool get _hasSeveral => widget.photoUrls.length > 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Null means there is no route around the strip: nothing can cover it.
    _isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    _syncTimer();
  }

  @override
  void didUpdateWidget(PhotoStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  /// Starts the timer when the photos have to change by themselves and
  /// stops it when they do not. A timer that is already running is left
  /// alone, so the wait for the next photo is not started over.
  void _syncTimer() {
    final shouldRun =
        _hasSeveral && !_isPaused && !_isHovered && !_reduceMotion && _isOnTop;

    if (!shouldRun) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(PhotoStrip.interval, (_) => _showNext());
    }
  }

  void _showNext() {
    if (!_pages.hasClients) return;
    _pages.nextPage(
      duration: PhotoStrip.slideDuration,
      curve: Curves.easeInOut,
    );
  }

  void _setHovered(bool isHovered) {
    _isHovered = isHovered;
    _syncTimer();
  }

  void _togglePaused() {
    setState(() => _isPaused = !_isPaused);
    _syncTimer();
  }

  @override
  Widget build(BuildContext context) {
    final photoUrls = widget.photoUrls;
    if (photoUrls.isEmpty) return const SizedBox.shrink();

    return MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: SizedBox(
        height: PhotoStrip.heightOf(context),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // A screen reader hears the two lines once, not once per photo;
            // the photos themselves say nothing.
            Semantics(
              container: true,
              label: '$_title. $_caption',
              child: ExcludeSemantics(
                child: PageView.builder(
                  controller: _pages,
                  // Builds the photo that comes next before it slides in,
                  // so it has had its five seconds to download.
                  allowImplicitScrolling: true,
                  // Without an end: after the last photo comes the first,
                  // sliding the same way.
                  itemCount: _hasSeveral ? null : 1,
                  itemBuilder: (context, index) => _StripPage(
                    url: photoUrls[index % photoUrls.length],
                    title: _title,
                    caption: _caption,
                  ),
                ),
              ),
            ),
            // The control is for whoever has no pointer to rest on the
            // strip. With less motion the photos do not change, so there is
            // nothing to pause.
            if (_hasSeveral && !_reduceMotion)
              PositionedDirectional(
                end: AppSpacing.md,
                bottom: AppSpacing.md,
                // The photo is opaque: the ink goes over it, so the hover
                // and the keyboard focus can be seen.
                child: Material(
                  type: MaterialType.transparency,
                  child: IconButton(
                    key: const Key('photo_strip_pause'),
                    tooltip: _isPaused ? _resumeLabel : _pauseLabel,
                    icon: Icon(
                      _isPaused
                          ? Icons.play_arrow_outlined
                          : Icons.pause_outlined,
                    ),
                    color: AppColors.onScrim,
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.touchTarget,
                      minHeight: AppSizes.touchTarget,
                    ),
                    onPressed: _togglePaused,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One photo of the strip with its veil and the two lines over it. The
/// lines belong to the page, so they slide away with their photo.
class _StripPage extends StatelessWidget {
  const _StripPage({
    required this.url,
    required this.title,
    required this.caption,
  });

  final String url;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        AppPhoto(url: url),
        const ColoredBox(color: AppColors.stripScrim),
        AppContent(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: isDesktop
                      ? AppTextStyles.stripTitle
                      : AppTextStyles.stripTitleCompact,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: isDesktop
                      ? AppTextStyles.scrimCaption
                      : AppTextStyles.scrimCaptionCompact,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Holds the place of the strip while the catalog loads, so the catalog
/// does not jump down when the photos arrive.
class PhotoStripSkeleton extends StatelessWidget {
  /// Creates the placeholder of the strip.
  const PhotoStripSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(
      height: PhotoStrip.heightOf(context),
      borderRadius: BorderRadius.zero,
    );
  }
}
