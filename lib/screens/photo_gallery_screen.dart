import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';
import '../services/session_service.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/responsive_helper.dart';
import '../view_models/details_viewmodel.dart';
import '../widgets/catalog/package_unavailable.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_photo.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';

/// Width over height of a photo: of one that takes the whole width of the
/// page from 600 px, and of any other (one of a pair, or one on a phone).
const double _wideAspectRatio = 16 / 9;
const double _photoAspectRatio = 3 / 2;

/// The rows of the page for [count] photos, each with the positions of its
/// photos. On a phone every photo has its row. From 600 px the page is laid
/// out like the catalog: the first photo goes wide, the others two per row,
/// and one left alone at the end goes wide too.
List<List<int>> _photoRows(int count, {required bool pairs}) {
  final rows = <List<int>>[];
  var next = 0;
  while (next < count) {
    final isPairRow = pairs && next > 0 && next + 1 < count;
    rows.add([next, if (isPairRow) next + 1]);
    next += isPairRow ? 2 : 1;
  }
  return rows;
}

/// The page with all the photos of a package, large and one after another.
/// A tap on a photo opens it on the viewer, and the arrow at the top left
/// goes back to the package, in every state of the page.
///
/// It has the address of its package, so it has the same states: the
/// photos, placeholders while the catalog is asked for the package, the
/// error with a way to try again, and the package that is not available.
/// A package without photos says so.
class PhotoGalleryScreen extends StatefulWidget {
  /// Creates the page of the photos of the package [serviceId]. The page of
  /// the package hands over the [service] it already has.
  const PhotoGalleryScreen({
    super.key,
    required this.serviceId,
    this.service,
    this.catalogService,
    this.sessionService,
  });

  /// The id the address carries.
  final int serviceId;

  /// The package, when whoever navigated here already had it.
  final TouristService? service;

  /// Brings the package; a test may pass its own.
  final CatalogService? catalogService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  @override
  State<PhotoGalleryScreen> createState() => _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState extends State<PhotoGalleryScreen> {
  /// Height of each placeholder while the package loads.
  static const double _skeletonHeight = 240;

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

  /// Goes back to the page of the package, its parent, handing it over.
  void _openPackage() {
    context.go(AppRoutes.package(widget.serviceId), extra: _viewModel.service);
  }

  /// Opens the photo at [index] on the viewer, handing the package over so
  /// the viewer does not ask for it again. The address counts from 1.
  void _openPhoto(int index) {
    context.go(
      AppRoutes.packagePhoto(widget.serviceId, index + 1),
      extra: _viewModel.service,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => AppShell(
        sessionService: widget.sessionService,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // The only way back at the top of the page, whatever the
                // page has to show under it.
                AppContent(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppBackButton(
                        key: const Key('gallery_back'),
                        onPressed: _openPackage,
                      ),
                    ),
                  ),
                ),
                _buildState(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildState(BuildContext context) {
    final service = _viewModel.service;
    final errorMessage = _viewModel.errorMessage;

    if (service == null) {
      if (errorMessage != null) {
        return AppContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
            child: AppErrorState(
              message: errorMessage,
              onRetry: _viewModel.loadPackage,
            ),
          ),
        );
      }
      if (_viewModel.isUnavailable) return const PackageUnavailable();
      return const AppContent(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: AppSkeletonList(itemHeight: _skeletonHeight, count: 2),
        ),
      );
    }

    final photos = service.imageUrls;
    final isPhone = ResponsiveHelper.isMobile(context);
    final rows = _photoRows(photos.length, pairs: !isPhone);

    return AppContent(
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.xxs,
          bottom: AppSpacing.section,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(service.name, style: AppTextStyles.h1),
            ),
            if (photos.isEmpty)
              const AppEmptyState(
                message: 'Este paquete no tiene fotos.',
                icon: Icons.landscape_outlined,
              )
            else ...[
              const SizedBox(height: AppSpacing.md),
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Row(
                    children: [
                      for (final index in row) ...[
                        if (index > row.first)
                          const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _GalleryPhoto(
                            url: photos[index],
                            label: 'Foto ${index + 1} de ${photos.length}',
                            onTap: () => _openPhoto(index),
                            aspectRatio: row.length == 1 && !isPhone
                                ? _wideAspectRatio
                                : _photoAspectRatio,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One photo of the page, with the corners of every photo of the client.
/// A tap opens it on the viewer; the ink goes over the photo, so the
/// pointer and the keyboard focus can be seen on it.
class _GalleryPhoto extends StatelessWidget {
  const _GalleryPhoto({
    required this.url,
    required this.label,
    required this.aspectRatio,
    required this.onTap,
  });

  final String url;
  final String label;
  final double aspectRatio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      image: true,
      button: true,
      child: ClipRRect(
        borderRadius: AppRadii.card,
        child: AspectRatio(
          aspectRatio: aspectRatio,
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
        ),
      ),
    );
  }
}
