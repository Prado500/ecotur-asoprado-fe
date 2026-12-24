import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import 'app_skeleton.dart';

/// A photo that comes from the network and fills the box it is given.
///
/// While it loads, if it fails or if there is no address, it paints the grey
/// loading placeholder: a card never shows a broken-image icon. The shape is
/// decided by whoever holds the photo (a card, the carousel), so the grey
/// reaches the corners of the box.
class AppPhoto extends StatelessWidget {
  /// Address of the photo. An empty one paints the placeholder.
  final String url;

  /// How the photo fits its box; by default it covers it.
  final BoxFit fit;

  /// Creates a photo for [url].
  const AppPhoto({super.key, required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    // A photo that is missing or broken is not loading: a screen reader must
    // not announce it as if it were.
    const noPhoto = ExcludeSemantics(child: _Placeholder());

    if (url.isEmpty) return noPhoto;

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      // The frame is null until the first one can be painted, also on the
      // platforms that report no download progress.
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          frame == null ? const _Placeholder() : child,
      errorBuilder: (context, error, stackTrace) => noPhoto,
    );
  }
}

/// The loading placeholder, stretched over the whole box of the photo.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.skeleton,
      child: AppSkeleton(height: double.infinity),
    );
  }
}
