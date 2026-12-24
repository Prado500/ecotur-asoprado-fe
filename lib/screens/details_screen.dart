import 'package:flutter/material.dart';
import '../models/tourist_service_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../view_models/details_viewmodel.dart';
import '../widgets/catalog/availability_label.dart';
import '../widgets/catalog/image_carousel.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';

/// The details of one package: its photos, what it is, what it costs and the
/// button to book it.
///
/// It asks the API for nothing: it paints the package the catalog hands over,
/// so it has no loading, empty or error state. On a phone the photos bleed to
/// the edges and the data rises over them on a sheet; on a desktop the photos
/// stand on the left and the data on the right.
class DetailsScreen extends StatefulWidget {
  /// The package to show.
  final TouristService service;

  /// Creates the details of [service].
  const DetailsScreen({super.key, required this.service});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  /// Height of the photos on a phone.
  static const double _photoHeight = 350;

  /// Proportion of the photos on a desktop.
  static const double _desktopPhotoAspectRatio = 4 / 3;

  /// How much of the photos the sheet covers on a phone.
  static const double _sheetOverlap = AppSpacing.xl;

  /// Room for the arrow back on a phone: its 48 px and the side margin of the
  /// page on each side, so the disc lines up with the content below.
  static const double _floatingBackWidth =
      AppSizes.touchTarget + AppSpacing.md * 2;

  late final DetailsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DetailsViewModel(widget.service);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = _viewModel.service;
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return Scaffold(
      // On a phone the photos start at the very top, behind a bar that only
      // holds the arrow back.
      extendBodyBehindAppBar: !isDesktop,
      appBar: isDesktop
          ? AppBar(
              leading: const AppBackButton(),
              shape: const Border(bottom: BorderSide(color: AppColors.line)),
            )
          : AppBar(
              backgroundColor: Colors.transparent,
              leadingWidth: _floatingBackWidth,
              // Over a photo the arrow needs its own white disc to be seen.
              leading: const Center(
                child: Material(
                  color: AppColors.surface,
                  shape: CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: AppBackButton(),
                ),
              ),
            ),
      body: SingleChildScrollView(
        child: isDesktop ? _buildDesktop(service) : _buildPhone(service),
      ),
      bottomNavigationBar: Material(
        color: AppColors.surface,
        shape: const Border(top: BorderSide(color: AppColors.line)),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            // The column keeps the bar as tall as its button: AppContent
            // alone would take all the height the screen offers.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppContent(child: _buildBookingButton(service, isDesktop)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Photos from edge to edge and, over their lower edge, the sheet with the
  /// data.
  Widget _buildPhone(TouristService service) {
    return Stack(
      children: [
        SizedBox(
          height: _photoHeight,
          width: double.infinity,
          child: ImageCarousel(
            imageUrls: service.imageUrls,
            bottomInset: _sheetOverlap,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: _photoHeight - _sheetOverlap),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.canvas,
              borderRadius: AppRadii.sheet,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: AppContent(child: _PackageInfo(service: service)),
            ),
          ),
        ),
      ],
    );
  }

  /// Two columns inside the content width: the photos and the data.
  Widget _buildDesktop(TouristService service) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
      child: AppContent(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: AppRadii.card,
                child: AspectRatio(
                  aspectRatio: _desktopPhotoAspectRatio,
                  child: ImageCarousel(imageUrls: service.imageUrls),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xxl),
            Expanded(child: _PackageInfo(service: service)),
          ],
        ),
      ),
    );
  }

  /// The only orange button of the screen. On a desktop it takes the width
  /// of the data column and sits under it.
  Widget _buildBookingButton(TouristService service, bool isDesktop) {
    final button = ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => AppButton.primary(
        label: service.isAvailable ? 'Reservar ahora' : 'No disponible',
        expand: true,
        isLoading: _viewModel.isProcessing,
        onPressed: service.isAvailable ? _viewModel.initiateBooking : null,
      ),
    );

    if (!isDesktop) return button;

    return Row(
      children: [
        const Spacer(),
        const SizedBox(width: AppSpacing.xxl),
        Expanded(child: button),
      ],
    );
  }
}

/// What the API says about the package: category, availability, name, price,
/// capacity and description.
class _PackageInfo extends StatelessWidget {
  final TouristService service;

  const _PackageInfo({required this.service});

  @override
  Widget build(BuildContext context) {
    final category = categoryLabel(service.category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Both rows wrap instead of overflowing when the window is narrow.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              if (category.isNotEmpty)
                Text(
                  category,
                  style: AppTextStyles.labelStrong.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              AvailabilityLabel(isAvailable: service.isAvailable),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(service.name, style: AppTextStyles.h1),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                '\$${service.basePrice.toStringAsFixed(0)} COP',
                style: AppTextStyles.h2,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.group_outlined,
                    size: AppSizes.icon,
                    color: AppColors.inkMuted,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: Text(
                      'Máx. ${service.maxCapacity} personas',
                      style: AppTextStyles.bodySmallStrong.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: Divider(),
        ),
        const Text('Acerca del recorrido', style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.sm),
        Text(service.description, style: AppTextStyles.body),
      ],
    );
  }
}
