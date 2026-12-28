import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../view_models/details_viewmodel.dart';
import '../widgets/catalog/photo_viewer.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_skeleton.dart';

/// The page of the photo viewer: one photo of a package, large, over black
/// and over the whole window, without the bar or the foot of the other
/// pages.
///
/// It has an address for each photo, so reloading opens the same photo
/// again. Opened by that address it has no package and asks for the
/// catalog, as the page of the photos does. Its states are four: a
/// placeholder while the catalog arrives, the error with a way to try
/// again, that the photo does not exist, and the photo. "Cerrar" works in
/// all of them and leads to the page of the photos.
class PhotoViewerScreen extends StatefulWidget {
  /// Creates the viewer on the photo [photoNumber] of the package
  /// [serviceId]. The page of the photos hands over the [service] it
  /// already has.
  const PhotoViewerScreen({
    super.key,
    required this.serviceId,
    required this.photoNumber,
    this.service,
    this.catalogService,
  });

  /// The id of the package the address carries.
  final int serviceId;

  /// The number of the photo the address carries: the first one is the 1.
  final int photoNumber;

  /// The package, when whoever navigated here already had it.
  final TouristService? service;

  /// Brings the package; a test may pass its own.
  final CatalogService? catalogService;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final DetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DetailsViewModel(
      widget.catalogService ?? CatalogService(),
      serviceId: widget.serviceId,
      service: widget.service,
    );
    // The photos come with the package: its days are not asked for here.
    if (_viewModel.service == null) _viewModel.loadPackage();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Leaves the viewer for the page of the photos, its parent, handing the
  /// package over. That page is still mounted below, as it was.
  void _close() {
    context.go(
      AppRoutes.packagePhotos(widget.serviceId),
      extra: _viewModel.service,
    );
  }

  /// Shows the photo at [index] by going to its address, so a reload opens
  /// that photo. The address replaces the one of the photo before it
  /// instead of adding an entry to the history of the browser: "back"
  /// leaves the viewer at once, however many photos went by (ADR-0008).
  void _showPhoto(int index) {
    Router.neglect(
      context,
      () => context.go(
        AppRoutes.packagePhoto(widget.serviceId, index + 1),
        extra: _viewModel.service,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final service = _viewModel.service;
        final errorMessage = _viewModel.errorMessage;

        if (service == null && errorMessage != null) {
          return PhotoViewerFrame(
            onClose: _close,
            child: _ViewerMessage(
              message: errorMessage,
              actionLabel: 'Reintentar',
              actionIcon: Icons.refresh_outlined,
              onAction: _viewModel.loadPackage,
            ),
          );
        }
        if (service == null && !_viewModel.isUnavailable) {
          return PhotoViewerFrame(
            onClose: _close,
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: AppSkeleton(height: double.infinity),
            ),
          );
        }

        // A package that is not in the catalog has no photo either: the
        // page of the photos says what happens with it.
        final photos = service?.imageUrls ?? const <String>[];
        final index = photoIndexFor(widget.photoNumber, photos.length);
        if (index == null) {
          return PhotoViewerFrame(
            onClose: _close,
            child: _ViewerMessage(
              key: const Key('viewer_no_photo'),
              message: 'Esta foto no existe.',
              actionKey: const Key('viewer_no_photo_gallery'),
              actionLabel: 'Ver todas las fotos',
              onAction: _close,
            ),
          );
        }

        return PhotoViewer(
          photoUrls: photos,
          index: index,
          onIndexChanged: _showPhoto,
          onClose: _close,
        );
      },
    );
  }
}

/// What the viewer says, over its black background, when it has no photo
/// to show, and the one thing the person can do about it.
class _ViewerMessage extends StatelessWidget {
  const _ViewerMessage({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.actionKey,
    this.actionIcon,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final Key? actionKey;
  final IconData? actionIcon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.onViewer),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton.secondary(
              key: actionKey,
              label: actionLabel,
              icon: actionIcon,
              onPressed: onAction,
            ),
          ],
        ),
      ),
    );
  }
}
