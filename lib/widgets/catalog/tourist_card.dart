import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app_router.dart';
import '../../models/tourist_service_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/labels.dart';
import '../../utils/responsive_helper.dart';
import '../common/app_card.dart';
import '../common/app_photo.dart';
import '../common/app_skeleton.dart';

/// Width over height of the photo of a card, and of its placeholder.
const double _photoAspectRatio = 3 / 2;

/// Width over height of the photo of the first card on a phone: taller
/// than the others, so the first package reads as the first.
const double _widePhotoAspectRatioPhone = 4 / 3;

/// Width over height of the photo of a wide card from 600 to 899 px, where
/// it takes the whole width of the page with the text under it: a wide
/// strip, so the card does not fill the window by itself.
const double _widePhotoAspectRatioTablet = 16 / 9;

/// Parts of the width that the photo and the text of a wide card take from
/// 900 px, where they go side by side.
const int _widePhotoFlex = 3;
const int _wideTextFlex = 2;

/// Lines of its description a card shows: two in a wide one, one in the
/// others. What does not fit ends in an ellipsis.
const int _wideDescriptionLines = 2;
const int _descriptionLines = 1;

/// Whether a wide card puts its photo beside its text: from 900 px.
bool _isSideBySide(BuildContext context, {required bool isWide}) =>
    isWide && ResponsiveHelper.isDesktop(context);

/// Width over height of the photo of a card that puts it over its text.
double _stackedPhotoAspectRatio(BuildContext context, {required bool isWide}) {
  if (!isWide) return _photoAspectRatio;
  return ResponsiveHelper.isMobile(context)
      ? _widePhotoAspectRatioPhone
      : _widePhotoAspectRatioTablet;
}

/// A package in the catalog: its photo, its category, its whole name, the
/// start of its description, its price and how many people it is for. The
/// whole card leads to the page of the package.
///
/// A wide card ([isWide]) is laid out like the opening story of a page:
/// larger photo, larger name and two lines of description. From 900 px its
/// photo goes beside its text: before it in the card that opens the
/// catalog, and after it ([photoAtEnd]) in the one that closes it.
///
/// When the catalog gives a card more height than it needs (the tallest
/// card of a row sets the height of the others), the price and the way to
/// the details stay at the bottom, so those of a row line up.
class TouristCard extends StatelessWidget {
  /// Creates the card of [service].
  const TouristCard({
    super.key,
    required this.service,
    this.isComingSoon = false,
    this.isWide = false,
    this.photoAtEnd = false,
  });

  /// The package the card shows.
  final TouristService service;

  /// Whether the API answered that the package has no day to book. Only
  /// then does the card say "Próximamente".
  final bool isComingSoon;

  /// Whether the card takes a row of its own: the first one, and the last
  /// one when it would be left alone in its row. Its place in the list the
  /// API gives is all that sets it apart: the card says nothing else about
  /// it.
  final bool isWide;

  /// Whether, side by side, the photo goes after the text. The card that
  /// closes the catalog mirrors the one that opens it.
  final bool photoAtEnd;

  /// Opens the page of the package. The address changes, so the page can be
  /// reloaded and linked; the package travels along so the page does not
  /// ask for it again.
  void _openDetails(BuildContext context) {
    context.go(AppRoutes.package(service.id), extra: service);
  }

  @override
  Widget build(BuildContext context) {
    final photo = _CardPhoto(
      url: service.primaryImageUrl,
      isComingSoon: isComingSoon,
    );
    final heading = _CardHeading(service: service, isWide: isWide);
    final footer = _CardFooter(service: service);

    final sidePhoto = Expanded(
      flex: _widePhotoFlex,
      child: AspectRatio(aspectRatio: _photoAspectRatio, child: photo),
    );
    final sideText = Expanded(
      flex: _wideTextFlex,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading,
            const SizedBox(height: AppSpacing.lg),
            footer,
          ],
        ),
      ),
    );

    // The whole card is the control: a screen reader hears it as a button.
    return Semantics(
      button: true,
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => _openDetails(context),
        child: _isSideBySide(context, isWide: isWide)
            // The photo sets the height of the card; a text that needs more
            // stretches the photo instead of being cut.
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: photoAtEnd
                      ? [sideText, sidePhoto]
                      : [sidePhoto, sideText],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AspectRatio(
                        aspectRatio: _stackedPhotoAspectRatio(
                          context,
                          isWide: isWide,
                        ),
                        child: photo,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          AppSpacing.md,
                          AppSpacing.md,
                          0,
                        ),
                        child: heading,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: footer,
                  ),
                ],
              ),
      ),
    );
  }
}

/// The photo of the package, filling the box the card gives it, with
/// "Próximamente" over it when the package has no day to book.
class _CardPhoto extends StatelessWidget {
  const _CardPhoto({required this.url, required this.isComingSoon});

  final String url;
  final bool isComingSoon;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AppPhoto(url: url),
        if (isComingSoon)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.sm),
            child: Align(
              alignment: Alignment.topLeft,
              child: _PhotoTag(label: 'Próximamente'),
            ),
          ),
      ],
    );
  }
}

/// What the package is: its category, its whole name and the start of its
/// description, one step larger in a wide card.
class _CardHeading extends StatelessWidget {
  const _CardHeading({required this.service, required this.isWide});

  final TouristService service;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final category = categoryLabel(service.category);
    final descriptionStyle = isWide
        ? AppTextStyles.body
        : AppTextStyles.bodySmall;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (category.isNotEmpty) ...[
          Text(
            category,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.xxs),
        ],
        // The whole name: a card grows with it instead of cutting it.
        Text(service.name, style: isWide ? AppTextStyles.h2 : AppTextStyles.h3),
        // The text of the API as it comes, cut to its lines. The whole of
        // it is in the details.
        if (service.description.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            service.description,
            maxLines: isWide ? _wideDescriptionLines : _descriptionLines,
            overflow: TextOverflow.ellipsis,
            style: descriptionStyle.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ],
    );
  }
}

/// What the package costs and how many people it is for, and under them
/// where a tap on the card leads.
class _CardFooter extends StatelessWidget {
  const _CardFooter({required this.service});

  final TouristService service;

  @override
  Widget build(BuildContext context) {
    final people = partySizeLabel(service.partySize);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xxs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(formatCop(service.basePrice), style: AppTextStyles.bodyStrong),
            if (people != null) _PeopleLabel(label: 'Para $people'),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const _DetailsHint(),
      ],
    );
  }
}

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

/// Holds the place of a [TouristCard] while the catalog loads, with the
/// shape the card will have: a block where the photo goes and lines where
/// the name, the description and the price go. With [isWide] it takes the
/// shape of the first card: from 900 px, the photo beside the lines.
///
/// A screen reader announces it once.
class TouristCardSkeleton extends StatelessWidget {
  /// Creates the placeholder of a card.
  const TouristCardSkeleton({super.key, this.isWide = false});

  /// Whether it holds the place of the first card of the catalog.
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    const photo = AppSkeleton(height: double.infinity);
    final lines = _SkeletonLines(isWide: isWide);

    return Semantics(
      label: 'Cargando',
      child: ExcludeSemantics(
        child: _isSideBySide(context, isWide: isWide)
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(
                      flex: _widePhotoFlex,
                      child: AspectRatio(
                        aspectRatio: _photoAspectRatio,
                        child: photo,
                      ),
                    ),
                    Expanded(
                      flex: _wideTextFlex,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: lines,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: _stackedPhotoAspectRatio(
                      context,
                      isWide: isWide,
                    ),
                    child: photo,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  lines,
                ],
              ),
      ),
    );
  }
}

/// The lines of a [TouristCardSkeleton]: one for the name, as many as the
/// card shows of the description, and a short one for the price.
class _SkeletonLines extends StatelessWidget {
  const _SkeletonLines({required this.isWide});

  final bool isWide;

  static const double _nameHeight = 24;
  static const double _textHeight = 16;

  /// Part of the width each line takes: the name, the last line of the
  /// description and the price.
  static const double _nameWidthFactor = 0.7;
  static const double _lastLineWidthFactor = 0.85;
  static const double _priceWidthFactor = 0.35;

  @override
  Widget build(BuildContext context) {
    final descriptionLines = isWide ? _wideDescriptionLines : _descriptionLines;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FractionallySizedBox(
          widthFactor: _nameWidthFactor,
          child: AppSkeleton(height: _nameHeight),
        ),
        for (var line = 1; line <= descriptionLines; line++) ...[
          const SizedBox(height: AppSpacing.xs),
          line < descriptionLines
              ? const AppSkeleton(height: _textHeight)
              : const FractionallySizedBox(
                  widthFactor: _lastLineWidthFactor,
                  child: AppSkeleton(height: _textHeight),
                ),
        ],
        const SizedBox(height: AppSpacing.sm),
        const FractionallySizedBox(
          widthFactor: _priceWidthFactor,
          child: AppSkeleton(height: _textHeight),
        ),
      ],
    );
  }
}
