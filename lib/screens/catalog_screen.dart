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

/// The public cover of the client: what Ecotur ASOPRADO is, over a photo,
/// and under it the catalog of packages with its four states: loading,
/// empty, error and with data.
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
  /// Rows of placeholders painted while the catalog loads.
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

  /// Cards per row: one on a phone, two from 600 px and three from 900 px.
  int _columnsFor(BuildContext context) {
    if (ResponsiveHelper.isMobile(context)) return 1;
    return ResponsiveHelper.isDesktop(context) ? 3 : 2;
  }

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
      return SliverList.builder(
        itemCount: _skeletonRows,
        itemBuilder: (context, rowIndex) => _CatalogRow(
          columns: columns,
          // A screen reader hears "loading" once, not once per card.
          cards: [
            for (var index = 0; index < columns; index++)
              rowIndex == 0 && index == 0
                  ? const TouristCardSkeleton()
                  : const ExcludeSemantics(child: TouristCardSkeleton()),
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

    // The list builds each row when it scrolls into view.
    return SliverList.builder(
      itemCount: (services.length / columns).ceil(),
      itemBuilder: (context, rowIndex) {
        final start = rowIndex * columns;
        final end = (start + columns).clamp(0, services.length);
        return _CatalogRow(
          columns: columns,
          cards: [
            for (final service in services.sublist(start, end))
              TouristCard(
                service: service,
                isComingSoon: _viewModel.isComingSoon(service),
              ),
          ],
        );
      },
    );
  }
}

/// The first thing anyone sees: the cover photo from edge to edge, under the
/// veil of the theme, with what the client is and the way down to the
/// packages written over it.
///
/// On a short phone the title climbs up to the bright sky of the photo,
/// where the veil that rises from the bottom is almost gone: there the
/// white text measured 1.9:1. The even veil under it brings the lowest
/// contrast under the title and the sentence to 4.7:1, measured over this
/// photo at window sizes from 320 × 568 to 1920 × 1080.
class _CoverHero extends StatelessWidget {
  const _CoverHero({required this.onExplore});

  /// Takes the person down to the catalog.
  final VoidCallback onExplore;

  static const String _photo = 'assets/images/portada-01.jpg';

  /// Part of the window height the cover takes, so the start of the catalog
  /// shows under it in the first view.
  static const double _heightFactor = 0.6;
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
        const Positioned.fill(child: ColoredBox(color: AppColors.photoScrim)),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: AppColors.photoVeil),
          ),
        ),
        // The text rests on the bottom, where the veil is darkest. With a
        // larger system font the cover grows instead of cutting it.
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: AppContent(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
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
                          style: titleStyle.copyWith(color: AppColors.onForest),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _textMaxWidth,
                      ),
                      child: Text(
                        'Ecotur ASOPRADO reúne los paquetes turísticos de '
                        'ASOPRADO. Elige una experiencia y conoce sus '
                        'detalles.',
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
