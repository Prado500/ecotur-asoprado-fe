import 'package:flutter/material.dart';
import '../../models/tourist_service_model.dart';
import '../../screens/details_screen.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/labels.dart';
import '../common/app_card.dart';
import '../common/app_photo.dart';
import '../common/app_skeleton.dart';

/// Width over height of the photo of a card, and of its placeholder.
const double _photoAspectRatio = 3 / 2;

/// A package in the catalog: its photo, its category, its whole name, its
/// price and how many people it is for. The whole card leads to its details.
///
/// When the catalog gives it more height than it needs (the tallest card of
/// a row sets the height of the others), the price and the way to the
/// details stay at the bottom, so those of a row line up.
class TouristCard extends StatelessWidget {
  /// Creates the card of [service].
  const TouristCard({
    super.key,
    required this.service,
    this.isComingSoon = false,
  });

  /// The package the card shows.
  final TouristService service;

  /// Whether the API answered that the package has no day to book. Only
  /// then does the card say "Próximamente".
  final bool isComingSoon;

  void _openDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(service: service)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = categoryLabel(service.category);
    final people = _peopleLabel(service.partySize);

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => _openDetails(context),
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
                    if (isComingSoon)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.sm),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: _PhotoTag(label: 'Próximamente'),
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
                    if (category.isNotEmpty) ...[
                      Text(
                        category,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                    ],
                    // The whole name: a card grows with it instead of
                    // cutting it.
                    Text(service.name, style: AppTextStyles.h3),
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
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatCop(service.basePrice),
                      style: AppTextStyles.bodyStrong,
                    ),
                    if (people != null) _PeopleLabel(label: people),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const _DetailsHint(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How many people a package is for, as the person reads it, or `null` when
/// the API gave no number to say.
String? _peopleLabel(int partySize) => switch (partySize) {
  < 1 => null,
  1 => 'Para 1 persona',
  _ => 'Para $partySize personas',
};

/// How many people the package is for, after an icon.
class _PeopleLabel extends StatelessWidget {
  const _PeopleLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.group_outlined,
          size: AppSizes.iconSmall,
          color: AppColors.inkMuted,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
          ),
        ),
      ],
    );
  }
}

/// Says where a tap on the card leads. It is not a button of its own: the
/// card is the control, so the keyboard stops once per package.
class _DetailsHint extends StatelessWidget {
  const _DetailsHint();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            'Ver detalles',
            style: AppTextStyles.bodySmallStrong.copyWith(
              color: AppColors.info,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
        const Icon(
          Icons.arrow_forward_outlined,
          size: AppSizes.iconSmall,
          color: AppColors.info,
        ),
      ],
    );
  }
}

/// A short notice written over the photo on a white tag, so it reads
/// whatever the photo shows.
class _PhotoTag extends StatelessWidget {
  const _PhotoTag({required this.label});

  final String label;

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

/// Holds the place of a [TouristCard] while the catalog loads: a block with
/// the shape of the photo and two lines where the name and the price go.
///
/// A screen reader announces it once.
class TouristCardSkeleton extends StatelessWidget {
  /// Creates the placeholder of a card.
  const TouristCardSkeleton({super.key});

  static const double _nameHeight = 24;
  static const double _priceHeight = 16;

  /// Part of the width the line of the name takes; the price, half of it.
  static const double _nameWidthFactor = 0.7;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cargando',
      child: const ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: _photoAspectRatio,
              child: AppSkeleton(height: double.infinity),
            ),
            SizedBox(height: AppSpacing.md),
            FractionallySizedBox(
              widthFactor: _nameWidthFactor,
              child: AppSkeleton(height: _nameHeight),
            ),
            SizedBox(height: AppSpacing.xs),
            FractionallySizedBox(
              widthFactor: _nameWidthFactor / 2,
              child: AppSkeleton(height: _priceHeight),
            ),
          ],
        ),
      ),
    );
  }
}
