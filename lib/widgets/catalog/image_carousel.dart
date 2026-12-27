import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../common/app_photo.dart';

/// The photos of a package on a phone: one at a time, filling the box it is
/// given, with a counter that says which one is on screen ("2 / 5").
///
/// It moves only when the person swipes: nothing changes under a finger
/// that is about to tap. A tap on a photo opens the page with all of them.
class ImageCarousel extends StatefulWidget {
  /// Creates a carousel for [imageUrls].
  const ImageCarousel({super.key, required this.imageUrls, this.onOpenGallery});

  /// Addresses of the photos, in the order they are shown.
  final List<String> imageUrls;

  /// Opens the page with all the photos. Without it a tap does nothing.
  final VoidCallback? onOpenGallery;

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photoCount = widget.imageUrls.length;

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: photoCount,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          // The tap lives inside each page, so it shares the gesture with
          // the swipe instead of taking it away.
          itemBuilder: (context, index) => Semantics(
            label: 'Foto ${index + 1} de $photoCount',
            image: true,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppPhoto(url: widget.imageUrls[index]),
                if (widget.onOpenGallery != null)
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: widget.onOpenGallery),
                  ),
              ],
            ),
          ),
        ),
        if (photoCount > 1)
          // The counter does not take the swipe away from the photos, and a
          // screen reader already hears which photo it is on.
          IgnorePointer(
            child: ExcludeSemantics(
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: _Counter(
                    key: const Key('carousel_counter'),
                    label: '${_currentIndex + 1} / $photoCount',
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Which photo is on screen, on a dark pill that reads over any photo.
class _Counter extends StatelessWidget {
  const _Counter({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.forest,
        borderRadius: AppRadii.pill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          label,
          style: AppTextStyles.labelStrong.copyWith(color: AppColors.onForest),
        ),
      ),
    );
  }
}
