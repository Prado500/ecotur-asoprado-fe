import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../common/app_button.dart';
import '../common/app_photo.dart';

/// The photos of a package side by side: a large one and, next to it, the
/// others, up to five in all.
///
/// The layout grows with the photos. One fills the block; two share it in
/// halves; from three on the first keeps its half and the others split the
/// other half, until four small ones fill it. A package with more than five
/// shows its first five here and all of them on the page [onOpenGallery]
/// leads to, which every photo opens with a tap.
class PhotoMosaic extends StatelessWidget {
  /// Creates the mosaic of [imageUrls], which has at least one photo.
  const PhotoMosaic({
    super.key,
    required this.imageUrls,
    required this.onOpenGallery,
    this.showAllPhotosButton = false,
  });

  /// Addresses of the photos, in the order the API gives them.
  final List<String> imageUrls;

  /// Opens the page with all the photos.
  final VoidCallback onOpenGallery;

  /// Whether the mosaic says, with a button of its own, that there is a
  /// page with all the photos: when not all of them fit here.
  final bool showAllPhotosButton;

  /// Width over height of the whole block.
  static const double _aspectRatio = 7 / 3;

  /// Photos the block shows at most.
  static const int _maxPhotos = 5;

  /// Space between two photos.
  static const double _gap = AppSpacing.xs;

  /// [children] side by side, each with the same width.
  static Widget _row(List<Widget> children) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[
        if (index > 0) const SizedBox(width: _gap),
        Expanded(child: child),
      ],
    ],
  );

  /// [children] one above the other, each with the same height.
  static Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[
        if (index > 0) const SizedBox(height: _gap),
        Expanded(child: child),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final photoCount = imageUrls.length;
    final tiles = [
      for (final (index, url) in imageUrls.take(_maxPhotos).indexed)
        _Tile(
          url: url,
          label: 'Foto ${index + 1} de $photoCount',
          onTap: onOpenGallery,
        ),
    ];

    final Widget photos = switch (tiles) {
      [] => const AppPhoto(url: ''),
      [final only] => only,
      [final first, final second] => _row([first, second]),
      [final first, final second, final third] => _row([
        first,
        _column([second, third]),
      ]),
      [final first, final second, final third, final fourth] => _row([
        first,
        _column([
          second,
          _row([third, fourth]),
        ]),
      ]),
      [
        final first,
        final second,
        final third,
        final fourth,
        final fifth,
        ...,
      ] =>
        _row([
          first,
          _column([
            _row([second, third]),
            _row([fourth, fifth]),
          ]),
        ]),
    };

    return AspectRatio(
      aspectRatio: _aspectRatio,
      child: ClipRRect(
        borderRadius: AppRadii.card,
        child: Stack(
          fit: StackFit.expand,
          children: [
            photos,
            if (showAllPhotosButton)
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: AppButton.secondary(
                    key: const Key('mosaic_show_all'),
                    label: 'Mostrar todas las fotos',
                    icon: Icons.grid_view_outlined,
                    onPressed: onOpenGallery,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One photo of the mosaic. The ink goes over the photo, so the pointer
/// and the keyboard focus can be seen on it.
class _Tile extends StatelessWidget {
  const _Tile({required this.url, required this.label, required this.onTap});

  final String url;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      image: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppPhoto(url: url),
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: onTap),
          ),
        ],
      ),
    );
  }
}
