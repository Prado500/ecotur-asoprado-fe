import 'package:flutter/material.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/responsive_helper.dart';
import '../view_models/catalog_viewmodel.dart';
import '../widgets/catalog/tourist_card.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/common/custom_bottom_nav_bar.dart';

/// The catalog of tourist packages, with its four states: loading, empty,
/// error and with data.
///
/// The bars depend on who looks at it: a tourist gets the brand and the
/// bottom bar; an administrator, who arrives from the board, gets a title and
/// the arrow back.
class CatalogScreen extends StatefulWidget {
  /// Brings the packages; a test may pass its own.
  final CatalogService? catalogService;

  /// Tells the role of whoever is signed in; a test may pass its own.
  final SessionService? sessionService;

  /// Creates the catalog; a test may pass its own services.
  const CatalogScreen({super.key, this.catalogService, this.sessionService});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  /// Height of the block that holds the place of a card while they load.
  static const double _cardSkeletonHeight = 420;

  /// Blocks painted in each column while the catalog loads.
  static const int _skeletonRows = 2;

  late final CatalogViewModel _viewModel;
  late final SessionService _sessionService;

  @override
  void initState() {
    super.initState();
    final service = widget.catalogService ?? CatalogService();
    _sessionService = widget.sessionService ?? SessionService.shared;
    _viewModel = CatalogViewModel(service);

    _sessionService.checkExistingSession();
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _sessionService,
      builder: (context, _) {
        final isAdmin =
            _sessionService.userRole == 'admin' ||
            _sessionService.userRole == 'superadmin';

        return Scaffold(
          appBar: AppBar(
            // The menu opens nothing yet: it is painted as before and is not
            // a button.
            leading: isAdmin
                ? const AppBackButton()
                : const Tooltip(
                    message: 'Menú',
                    child: Icon(Icons.menu_outlined, color: AppColors.inkMuted),
                  ),
            title: Text(isAdmin ? 'Catálogo público' : 'ECOTUR ASOPRADO'),
            centerTitle: true,
            shape: const Border(bottom: BorderSide(color: AppColors.line)),
          ),
          body: SafeArea(
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) => CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: _CatalogHeader()),
                  _buildState(context),
                ],
              ),
            ),
          ),
          // The bottom bar belongs to the tourist; an administrator goes back
          // with the arrow.
          bottomNavigationBar: isAdmin
              ? null
              : const CustomBottomNavBar(currentIndex: 0),
        );
      },
    );
  }

  /// The part of the page that depends on the request, as a sliver: loading,
  /// error, empty or the rows of cards.
  Widget _buildState(BuildContext context) {
    final columns = _columnsFor(context);

    if (_viewModel.isLoading) {
      return SliverToBoxAdapter(
        child: AppContent(child: _buildSkeleton(columns)),
      );
    }

    if (_viewModel.errorMessage != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: AppContent(
          child: AppErrorState(
            message: _viewModel.errorMessage!,
            onRetry: _viewModel.loadCatalog,
          ),
        ),
      );
    }

    final services = _viewModel.services;
    if (services.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: AppContent(
          child: AppEmptyState(message: 'Aún no hay paquetes disponibles.'),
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
          services: services.sublist(start, end),
          columns: columns,
        );
      },
    );
  }

  /// Grey blocks laid out like the cards: as many columns as the cards will
  /// have. Only the first column is announced to a screen reader.
  Widget _buildSkeleton(int columns) {
    const column = AppSkeletonList(
      itemHeight: _cardSkeletonHeight,
      count: _skeletonRows,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < columns; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: index == 0 ? column : const ExcludeSemantics(child: column),
          ),
        ],
      ],
    );
  }
}

/// Title of the catalog and the sentence under it.
class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader();

  @override
  Widget build(BuildContext context) {
    return AppContent(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Servicios turísticos',
              key: Key('catalog_title'),
              style: AppTextStyles.h1,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Elige una experiencia en Prado, Tolima, y mira sus detalles.',
              style: AppTextStyles.body.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// One row of the catalog: up to [columns] cards of the same height. A row
/// that is not full keeps the width of its cards and leaves the rest empty.
class _CatalogRow extends StatelessWidget {
  final List<TouristService> services;
  final int columns;

  const _CatalogRow({required this.services, required this.columns});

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
                  child: index < services.length
                      ? TouristCard(service: services[index])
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
