import 'package:flutter/material.dart';
import '../services/catalog_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../view_models/catalog_viewmodel.dart';
import '../widgets/catalog/tourist_card.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_pill_selector.dart';
import '../widgets/common/app_shell.dart';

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

/// The public cover of the client: what Ecotur ASOPRADO is, over a photo,
/// and under it the catalog of packages with its four states: loading,
/// empty, error and with data.
///
/// The catalog is laid out like an editorial page: the first package the
/// API lists takes the whole width, and the others follow two per row from
/// 600 px and one per row on a phone. Where they go two per row, a last
/// package left alone takes the whole width too.
///
/// Anyone can open it, with or without a session. "Experiencias", in the bar
/// and above the cards, leaves only the packages of a category.
class CatalogScreen extends StatefulWidget {
  /// Brings the packages; a test may pass its own.
  final CatalogService? catalogService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  /// Creates the cover; a test may pass its own services.
  const CatalogScreen({super.key, this.catalogService, this.sessionService});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  /// Rows of placeholders painted while the catalog loads: the one of the
  /// first card and one row of the others.
  static const int _skeletonRows = 2;

  /// How long the page takes to scroll down to the catalog.
  static const Duration _scrollDuration = Duration(milliseconds: 300);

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
      builder: (context, _) => AppShell(
        sessionService: widget.sessionService,
        categories: _viewModel.categories,
        onCategorySelected: _showCategory,
        slivers: [
          SliverToBoxAdapter(child: _CoverHero(onExplore: _scrollToCatalog)),
          SliverToBoxAdapter(
            key: _catalogKey,
            child: _CatalogHeader(
              categories: _viewModel.categories,
              selectedCategory: _viewModel.selectedCategory,
              onCategorySelected: _viewModel.selectCategory,
            ),
          ),
          _buildState(context),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.section)),
        ],
      ),
    );
  }

  /// The part of the page that depends on the request, as a sliver: loading,
  /// error, empty or the rows of cards.
  Widget _buildState(BuildContext context) {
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

    if (_viewModel.errorMessage != null) {
      return SliverToBoxAdapter(
        child: AppContent(
          child: AppErrorState(
            message: _viewModel.errorMessage!,
            onRetry: _viewModel.loadCatalog,
          ),
        ),
      );
    }

    final services = _viewModel.visibleServices;
    if (services.isEmpty) {
      return SliverToBoxAdapter(
        child: AppContent(
          child: AppEmptyState(
            message: _viewModel.selectedCategory == null
                ? 'Aún no hay paquetes disponibles.'
                : 'No hay paquetes en esta categoría.',
          ),
        ),
      );
    }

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

/// The first thing anyone sees: the cover photo from edge to edge, with
/// what the client is and the way down to the packages written over it.
///
/// The photo has a veil only behind the text. The text rests on the bottom
/// and the veil of the theme is laid behind it, as wide as the photo and a
/// third taller than the text: under the text it keeps its full opacity,
/// and above it fades out, so the rest of the photo is shown as it is.
///
/// On a short phone the title climbs up to the bright sky of the photo,
/// where white text with no veil measured 1.3:1. With the veil behind it,
/// the lowest contrast under the title is 5.5:1 and under the sentence
/// 6.9:1, taking the brightest pixel under each, over this photo and at 16
/// window sizes from 320 × 568 to 1920 × 1080. The veil alone keeps 4.8:1
/// over a white photo, so another photo does not ask for another veil.
class _CoverHero extends StatelessWidget {
  const _CoverHero({required this.onExplore});

  /// Takes the person down to the catalog.
  final VoidCallback onExplore;

  static const String _photo = 'assets/images/portada-01.jpg';

  /// Part of the window height the cover takes, so the start of the catalog
  /// shows under it in the first view.
  static const double _heightFactor = 0.66;
  static const double _minHeight = 360;
  static const double _maxHeight = 560;

  /// Widest the title gets: on a desktop it fits in one line.
  static const double _titleMaxWidth = 800;

  /// Widest the sentence under the title gets, so its lines stay easy to
  /// read on a desktop.
  static const double _textMaxWidth = 640;

  /// The last two words are joined by a no-break space, so a narrow window
  /// never leaves "espera" alone on its line.
  static const String _title = 'Prado, Tolima, te\u00A0espera';

  /// What the client is and what to do here, in one sentence.
  static const String _sentence =
      'Conoce los paquetes turísticos de ASOPRADO y elige tu experiencia.';

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final height = (MediaQuery.sizeOf(context).height * _heightFactor).clamp(
      _minHeight,
      _maxHeight,
    );
    final titleStyle = isDesktop
        ? AppTextStyles.displayLarge
        : AppTextStyles.displaySmall;

    return Stack(
      children: [
        // The dark green stays behind while the photo is decoded, so the
        // text can be read from the first frame.
        const Positioned.fill(child: ColoredBox(color: AppColors.forest)),
        const Positioned.fill(
          child: ExcludeSemantics(
            child: Image(image: AssetImage(_photo), fit: BoxFit.cover),
          ),
        ),
        // The text rests on the bottom, with the veil behind it. The veil
        // takes its height from the text: the text fills the part that
        // keeps the full opacity, whatever the size of the letter, and the
        // part that fades stays above the title. With a larger system font
        // the cover grows instead of cutting the text.
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: DecoratedBox(
              decoration: const BoxDecoration(gradient: AppColors.coverVeil),
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1 / AppColors.coverVeilTextFraction,
                child: AppContent(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      bottom: AppSpacing.xxl,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _titleMaxWidth,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(
                              _title,
                              style: titleStyle.copyWith(
                                color: AppColors.onForest,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _textMaxWidth,
                          ),
                          child: Text(
                            _sentence,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.onForest,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppButton.primary(
                          label: 'Ver experiencias',
                          icon: Icons.arrow_downward_outlined,
                          onPressed: onExplore,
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
