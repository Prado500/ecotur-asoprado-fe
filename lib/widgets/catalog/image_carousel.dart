import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../common/app_photo.dart';

/// The photos of a package, one at a time, filling the box it is given.
///
/// The veil of the theme rises from the bottom of the photos. With more than
/// one photo the carousel moves on by itself every few seconds, starts
/// counting again when the user swipes, and paints a dot per photo over the
/// veil. With no photo it paints the loading placeholder.
class ImageCarousel extends StatefulWidget {
  /// Addresses of the photos, in the order they are shown.
  final List<String> imageUrls;

  /// Height of the strip at the bottom that the caller covers with something
  /// else (the sheet of the details screen on a phone). The dots stay above
  /// it.
  final double bottomInset;

  /// Creates a carousel for [imageUrls].
  const ImageCarousel({
    super.key,
    required this.imageUrls,
    this.bottomInset = 0,
  });

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  static const Duration _autoPlayInterval = Duration(seconds: 5);
  static const Duration _slideDuration = Duration(milliseconds: 500);

  /// Part of the height of the photo, from the bottom, that the veil covers.
  static const double _veilFraction = 1 / 3;
  static const double _dotSize = 8;
  static const double _currentDotWidth = 24;

  int _currentIndex = 0;
  late PageController _pageController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);

    if (widget.imageUrls.length > 1) {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(_autoPlayInterval, (timer) {
      int nextIndex = _currentIndex + 1;
      if (nextIndex >= widget.imageUrls.length) {
        nextIndex = 0;
      }
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          nextIndex,
          duration: _slideDuration,
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _onUserInteraction(int newIndex) {
    setState(() {
      _currentIndex = newIndex;
    });
    _timer?.cancel();
    if (widget.imageUrls.length > 1) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: widget.imageUrls.isEmpty ? 1 : widget.imageUrls.length,
          onPageChanged: _onUserInteraction,
          itemBuilder: (context, index) => AppPhoto(
            url: widget.imageUrls.isEmpty ? '' : widget.imageUrls[index],
          ),
        ),
        // Neither the veil nor the dots take the swipe away from the photos.
        if (widget.imageUrls.isNotEmpty)
          const IgnorePointer(
            child: FractionallySizedBox(
              alignment: Alignment.bottomCenter,
              heightFactor: _veilFraction,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.photoVeil),
              ),
            ),
          ),
        if (widget.imageUrls.length > 1)
          IgnorePointer(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: widget.bottomInset + AppSpacing.md,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, _) in widget.imageUrls.indexed)
                      AnimatedContainer(
                        duration: kThemeAnimationDuration,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxs,
                        ),
                        width: index == _currentIndex
                            ? _currentDotWidth
                            : _dotSize,
                        height: _dotSize,
                        decoration: const BoxDecoration(
                          color: AppColors.onForest,
                          borderRadius: AppRadii.pill,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
