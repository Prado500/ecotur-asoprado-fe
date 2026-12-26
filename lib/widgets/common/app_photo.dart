import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import 'app_skeleton.dart';

/// A photo that comes from the network and fills the box it is given.
///
/// It paints one of three things. While the photo downloads, the loading
/// placeholder. Once it arrives, the photo. And when there is no photo to
/// show (no address, or the download failed) a panel of its own, which does
/// not move and looks nothing like the placeholder: someone who waits can
/// tell that nothing else is coming. A card never shows a broken-image icon.
///
/// The shape is decided by whoever holds the photo (a card, the carousel),
/// so the three reach the corners of the box.
class AppPhoto extends StatelessWidget {
  /// Address of the photo. An empty one paints the panel of a missing photo.
  final String url;

  /// How the photo fits its box; by default it covers it.
  final BoxFit fit;

  /// Creates a photo for [url].
  const AppPhoto({super.key, required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _MissingPhoto();

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      // The frame is null until the first one can be painted, also on the
      // platforms that report no download progress.
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          frame == null
          ? const AppSkeleton(
              height: double.infinity,
              borderRadius: BorderRadius.zero,
            )
          : child,
      errorBuilder: (context, error, stackTrace) => const _MissingPhoto(),
    );
  }
}

/// What stands where a photo should be and there is none to show.
///
/// It says nothing: the client cannot tell a package without photos from a
/// photo that did not download, and a screen reader has nothing to
/// announce. It is not loading, so it is not announced as if it were.
class _MissingPhoto extends StatelessWidget {
  const _MissingPhoto();

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: ColoredBox(
        key: Key('photo_missing'),
        color: AppColors.photoMissing,
        child: Center(
          // A box smaller than the icon (a thumbnail) shrinks it.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xs),
              child: Icon(
                Icons.landscape_outlined,
                size: AppSizes.iconLarge,
                color: AppColors.onForestMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
