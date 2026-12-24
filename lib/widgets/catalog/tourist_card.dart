import 'package:flutter/material.dart';
import '../../models/tourist_service_model.dart';
import '../../screens/details_screen.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/labels.dart';
import '../common/app_button.dart';
import '../common/app_card.dart';
import '../common/app_photo.dart';
import 'availability_label.dart';

/// A package in the catalog: its photo with the category over it, its name,
/// two lines of its description, whether it is available and the way to its
/// details.
///
/// When the catalog gives it more height than it needs (the tallest card of
/// a row sets the height of the others), the availability and the button stay
/// at the bottom, so the buttons of a row line up.
class TouristCard extends StatelessWidget {
  /// The package the card shows.
  final TouristService service;

  /// Creates the card of [service].
  const TouristCard({super.key, required this.service});

  static const double _photoAspectRatio = 3 / 2;

  @override
  Widget build(BuildContext context) {
    final category = categoryLabel(service.category);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: _photoAspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppPhoto(url: service.primaryImageUrl),
                    if (category.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: _CategoryTag(label: category),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AvailabilityLabel(isAvailable: service.isAvailable),
                const SizedBox(height: AppSpacing.md),
                AppButton.secondary(
                  label: 'Ver detalles',
                  expand: true,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailsScreen(service: service),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The category of the package, written over its photo on a white tag so it
/// reads whatever the photo shows.
class _CategoryTag extends StatelessWidget {
  final String label;

  const _CategoryTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.labelStrong,
        ),
      ),
    );
  }
}
