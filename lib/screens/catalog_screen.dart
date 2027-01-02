import 'package:flutter/material.dart';
import '../services/catalog_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../view_models/catalog_viewmodel.dart';
import '../widgets/catalog/photo_strip.dart';
import '../widgets/catalog/tourist_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_pill_selector.dart';
import '../widgets/common/app_shell.dart';

/// The cover photo as it is kept for the widest screens: 3840 × 2563 px.
const String coverPhotoLarge = 'assets/images/portada-02.jpg';

/// The same photo at 1600 × 1068 px, for a cover that it fills without
/// being stretched.
const String coverPhotoSmall = 'assets/images/portada-02-movil.jpg';

/// Size of [coverPhotoSmall], in pixels of the file.
const Size coverPhotoSmallSize = Size(1600, 1068);

/// Which file of the cover photo is painted in a cover of [boxSize] logical
/// pixels, on a screen with [devicePixelRatio] physical pixels in each.
///
/// The small one only where it is not stretched: the cover, in physical
/// pixels, is no wider and no taller than the file. Anywhere else, the
/// large one. The small file is never picked to save weight: a sharp photo
/// comes first.
String coverPhotoFor(Size boxSize, double devicePixelRatio) {
  final physical = boxSize * devicePixelRatio;
  final fitsSmall =
      physical.width <= coverPhotoSmallSize.width &&
      physical.height <= coverPhotoSmallSize.height;
  return fitsSmall ? coverPhotoSmall : coverPhotoLarge;
}

/// Which cards of a catalog of [count] packages take a whole row where the
/// others go two per row, by their place in the list.
///
/// The first one always does. The last one does too when it would be left
/// alone in its row, which happens when an odd number of packages follows
/// the first: it goes wide so the page closes without a gap.
Set<int> wideCardIndexes(int count) => {
  if (count > 0) 0,
  if (count > 1 && count.isEven) count - 1,
};

/// The public cover of the client: a photo of the Prado reservoir with two
/// lines over it, a strip that slides through the photos of the packages,
/// and under them the catalog with its four states: loading, empty, error
/// and with data.
///
/// The catalog is laid out like an editorial page: the first package the
/// API lists takes the whole width, and the others follow two per row from
/// 600 px and one per row on a phone. Where they go two per row, a last
/// package left alone takes the whole width too.
///
/// Anyone can open it, with or without a session. "Experiencias", in the bar
/// and above the cards, leaves only the packages of a category.
///
/// It is also the entry: whoever is sent here without asking, because the
/// API ended their session, reads why in a [notice] above the photo, where
/// it is seen without scrolling.
class CatalogScreen extends StatefulWidget {
  /// Brings the packages; a test may pass its own.
  final CatalogService? catalogService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  /// Brings the legal texts the foot opens; a test may pass its own.
  final UserService? userService;

  /// What the entry tells whoever was sent to it, or `null` when there is
  /// nothing to tell.
  final String? notice;

  /// Creates the cover; a test may pass its own services.
  const CatalogScreen({
    super.key,
    this.catalogService,
    this.sessionService,
    this.userService,
    this.notice,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  /// Rows of placeholders painted while the catalog loads: the one of the
  /// first card and one row of the others.
  static const int _skeletonRows = 2;

  /// How long the page takes to scroll down to the catalog.
  static const Duration _scrollDuration = Duration(milliseconds: 300);

  /// The band between the cover and the strip of photos.
  static const EdgeInsets _stripBand = EdgeInsets.only(top: AppSpacing.section);

  /// Marks where the catalog starts, to scroll down to it.
  final GlobalKey _catalogKey = GlobalKey();

  late final CatalogViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CatalogViewModel(widget.catalogService ?? CatalogService());
    _viewModel.loadCatalog();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Cards per row after the first one, which goes alone: one on a phone
  /// and two from 600 px.
  int _columnsFor(BuildContext context) =>
      ResponsiveHelper.isMobile(context) ? 1 : 2;

  /// Brings the start of the catalog to the top of the window. The movement
  /// shows that the page went down and not somewhere else; whoever asked
  /// the system for less motion gets there at once.
  void _scrollToCatalog() {
    final target = _catalogKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : _scrollDuration,
      curve: Curves.easeInOut,
    );
  }

  /// What "Experiencias" does in the bar: filters and goes to the cards.
  void _showCategory(String? category) {
    _viewModel.selectCategory(category);
    _scrollToCatalog();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final message = _buildMessage();
        final rows = _buildRows(context);
        final notice = widget.notice;

        return AppShell(
          sessionService: widget.sessionService,
          userService: widget.userService,
          categories: _viewModel.categories,
          onCategorySelected: _showCategory,
          slivers: [
            // Above the photo: the catalog starts a window and a half
            // further down, and a notice next to it would not be seen.
            if (notice != null)
              SliverToBoxAdapter(
                child: AppContent(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: AppNotice(
                        key: const Key('session_ended_notice'),
                        message: notice,
                      ),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: _CoverHero()),
            // The strip keeps its place while the catalog loads. It is left
            // out when there is no photo to show: the catalog failed, is
            // empty or none of its packages has one. A band of the page
            // colour sets it apart from the cover, and comes and goes with
            // it: without the strip, the catalog already keeps that same
            // distance over its title.
            if (_viewModel.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: _stripBand,
                  child: PhotoStripSkeleton(),
                ),
              )
            else if (_viewModel.stripPhotoUrls.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: _stripBand,
                  child: PhotoStrip(photoUrls: _viewModel.stripPhotoUrls),
                ),
              ),
            // A catalog that failed or has nothing to show is a single
            // message: it shares the box of the title it belongs to, so the
            // two are laid out together wherever the cover leaves them.
            SliverToBoxAdapter(
              key: _catalogKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CatalogHeader(
                    categories: _viewModel.categories,
                    selectedCategory: _viewModel.selectedCategory,
                    onCategorySelected: _viewModel.selectCategory,
                  ),
                  if (message != null) AppContent(child: message),
                ],
              ),
            ),
            ?rows,
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.section),
            ),
          ],
        );
      },
    );
  }

  /// What the catalog says when it has no rows to paint: the error, with
  /// its way to try again, or that there are no packages. Null while it
  /// loads and when there are cards.
  Widget? _buildMessage() {
    if (_viewModel.isLoading) return null;

    if (_viewModel.errorMessage != null) {
      return AppErrorState(
        message: _viewModel.errorMessage!,
        onRetry: _viewModel.loadCatalog,
      );
    }

    if (_viewModel.visibleServices.isEmpty) {
      return AppEmptyState(
        message: _viewModel.selectedCategory == null
            ? 'Aún no hay paquetes disponibles.'
            : 'No hay paquetes en esta categoría.',
      );
    }

    return null;
  }

  /// The rows of the catalog, as a sliver: the placeholders while it loads
  /// or the cards. Null when the catalog failed or is empty, which
  /// [_buildMessage] says.
  Widget? _buildRows(BuildContext context) {
    final columns = _columnsFor(context);

    if (_viewModel.isLoading) {
      // The placeholders take the shape of the page they stand for. A
      // screen reader hears "loading" once, not once per card.
      return SliverList.builder(
        itemCount: _skeletonRows,
        itemBuilder: (context, rowIndex) => rowIndex == 0
            ? const _CatalogRow(
                columns: 1,
                cards: [TouristCardSkeleton(isWide: true)],
              )
            : _CatalogRow(
                columns: columns,
                cards: [
                  for (var index = 0; index < columns; index++)
                    const ExcludeSemantics(child: TouristCardSkeleton()),
                ],
              ),
      );
    }

    final services = _viewModel.visibleServices;
    if (_viewModel.errorMessage != null || services.isEmpty) return null;

    // The first of what is shown, in the order of the API, opens the page
    // on a row of its own; the others fill the rows under it. Where a row
    // holds two, a last one left alone closes the page on a row of its own
    // too. On a phone every card has its row, so only the first is wide.
    final wide = columns > 1 ? wideCardIndexes(services.length) : const {0};

    // The list builds each row when it scrolls into view.
    return SliverList.builder(
      itemCount: 1 + ((services.length - 1) / columns).ceil(),
      itemBuilder: (context, rowIndex) {
        final start = rowIndex == 0 ? 0 : 1 + (rowIndex - 1) * columns;
        final isWideRow = wide.contains(start);
        final end = isWideRow
            ? start + 1
            : (start + columns).clamp(0, services.length);

        return _CatalogRow(
          columns: isWideRow ? 1 : columns,
          cards: [
            for (var index = start; index < end; index++)
              TouristCard(
                service: services[index],
                isComingSoon: _viewModel.isComingSoon(services[index]),
                isWide: isWideRow,
                // The one that closes the page mirrors the one that opens
                // it.
                photoAtEnd: isWideRow && index > 0,
              ),
          ],
        );
      },
    );
  }
}

/// The first thing anyone sees: the cover photo from edge to edge, under an
/// even black veil, with a title and a line centred over it. It has no
/// button: the catalog is further down and "Experiencias", in the bar,
/// leads to it.
///
/// The text rises as it fades in, once, when the cover is mounted; whoever
/// asked the system for less motion finds it in place.
///
/// With the veil at 54 %, the lowest contrast of the white text is 6.7:1
/// under the title and 7.7:1 under the line, taking the brightest pixel of
/// the photo under each at 18 window sizes, from 320 × 568 to 2560 × 1440,
/// and at three screen densities. The veil alone keeps 4.6:1 over a white
/// photo.
class _CoverHero extends StatefulWidget {
  const _CoverHero();

  @override
  State<_CoverHero> createState() => _CoverHeroState();
}

class _CoverHeroState extends State<_CoverHero>
    with SingleTickerProviderStateMixin {
  /// Part of the window height the cover takes. It has no limit above or
  /// below: it only grows past it when the text needs more room.
  static const double _heightFactor = 0.84;

  /// How long the text takes to rise into place.
  static const Duration _riseDuration = Duration(milliseconds: 1250);

  /// How far below its place the text starts.
  static const double _riseDistance = AppSpacing.section;

  static const String _title = 'VIVE TU TERRITORIO';
  static const String _subtitle = 'CONOCE TU PAÍS';

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _riseDuration,
  );

  /// How far the text has come: 0 below its place and transparent, 1 in
  /// place. It slows down as it arrives.
  late final Animation<double> _rise = _controller.drive(
    CurveTween(curve: Curves.easeOut),
  );

  /// Whether the text was already brought in: it rises once in the life of
  /// the cover, also if the cover is rebuilt.
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final window = MediaQuery.sizeOf(context);
    final height = window.height * _heightFactor;
    final photo = coverPhotoFor(
      Size(window.width, height),
      MediaQuery.devicePixelRatioOf(context),
    );

    return Stack(
      children: [
        // The dark green stays behind while the photo is decoded, so the
        // text can be read from the first frame.
        const Positioned.fill(child: ColoredBox(color: AppColors.forest)),
        Positioned.fill(
          child: ExcludeSemantics(
            child: Image(
              image: AssetImage(photo),
              fit: BoxFit.cover,
              // A window that is resized past the size of the small file
              // keeps it on screen until the large one is decoded.
              gaplessPlayback: true,
            ),
          ),
        ),
        const Positioned.fill(child: ColoredBox(color: AppColors.coverScrim)),
        // The text sets the least the cover measures: with a larger system
        // font the cover grows instead of cutting it.
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Center(
            child: AppContent(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: FadeTransition(
                  opacity: _rise,
                  child: AnimatedBuilder(
                    animation: _rise,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, (1 - _rise.value) * _riseDistance),
                      child: child,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            _title,
                            key: const Key('cover_title'),
                            textAlign: TextAlign.center,
                            style: isDesktop
                                ? AppTextStyles.coverTitle
                                : AppTextStyles.coverTitleCompact,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _subtitle,
                          key: const Key('cover_subtitle'),
                          textAlign: TextAlign.center,
                          style: isDesktop
                              ? AppTextStyles.scrimCaption
                              : AppTextStyles.scrimCaptionCompact,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Where the catalog starts: its title and, when the packages are there,
/// the categories that filter them.
class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader({
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    return AppContent(
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.section,
          bottom: AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: const Text(
                'Experiencias',
                key: Key('catalog_title'),
                style: AppTextStyles.h2,
              ),
            ),
            if (categories.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              AppPillSelector<String?>(
                selected: selectedCategory,
                onSelected: onCategorySelected,
                options: [
                  const AppPillOption(value: null, label: 'Todas'),
                  for (final category in categories)
                    AppPillOption(
                      value: category,
                      label: categoryLabel(category),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One row of the catalog: up to [columns] cards of the same height. A row
/// that is not full keeps the width of its cards and leaves the rest empty.
class _CatalogRow extends StatelessWidget {
  const _CatalogRow({required this.cards, required this.columns});

  /// The cards of the row, or their placeholders while they load.
  final List<Widget> cards;

  /// How many cards a full row holds.
  final int columns;

  @override
  Widget build(BuildContext context) {
    return AppContent(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        // The tallest card sets the height of the row.
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < columns; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.xl),
                Expanded(
                  child: index < cards.length
                      ? cards[index]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
