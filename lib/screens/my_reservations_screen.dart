import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../services/reservation_service.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/labels.dart';
import '../view_models/my_reservations_viewmodel.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_pill_selector.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/reservations/reservation_card.dart';
import '../widgets/reservations/reservation_filters.dart';

/// The page with the reservations of the tourist who is signed in, with an
/// address of its own.
///
/// It shows one of the five groups of the API at a time, the upcoming ones
/// first, and each group has its four states: placeholders while it loads,
/// that it has none, the error with a way to try again, and its
/// reservations, one per row, 20 at a time. The group with all of them can
/// be narrowed by state and by date. A reservation opens its own page, and
/// one that waits for its payment can also be paid from here.
///
/// The page of a reservation goes over this one, which stays mounted with
/// its group and its filters. When that page closes, the list is asked for
/// again: the reservation may have been paid there.
class MyReservationsScreen extends StatefulWidget {
  /// Creates the page; a test may pass its own services.
  const MyReservationsScreen({
    super.key,
    this.isInFront = true,
    this.reservationService,
    this.urlOpenerService,
    this.sessionService,
  });

  /// Whether this is the page the person sees, and not the one under the
  /// page of a reservation. The list is asked for each time it comes to the
  /// front.
  final bool isInFront;

  /// Lists the reservations and asks for a payment; a test may pass its own.
  final ReservationService? reservationService;

  /// Opens the payment page; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  /// Height of a placeholder: about the one of a reservation.
  static const double _skeletonHeight = 160;

  late final MyReservationsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MyReservationsViewModel(
      widget.reservationService ?? ReservationService(),
      widget.urlOpenerService ?? UrlOpenerService(),
    );
    if (widget.isInFront) _viewModel.load();
  }

  @override
  void didUpdateWidget(MyReservationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isInFront && !oldWidget.isInFront) _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Opens the page of the reservation [id], which has its own address.
  void _openReservation(int id) => context.go(AppRoutes.reservation(id));

  /// Goes to the cover, where every package is.
  void _openCatalog() => context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    return AppShell(
      sessionService: widget.sessionService,
      urlOpenerService: widget.urlOpenerService,
      slivers: [
        SliverToBoxAdapter(
          child: AppContent(
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.xl,
                bottom: AppSpacing.section,
              ),
              child: ListenableBuilder(
                listenable: _viewModel,
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      header: true,
                      child: const Text(
                        'Mis reservas',
                        style: AppTextStyles.h1,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppPillSelector<String>(
                      key: const Key('reservations_groups'),
                      options: [
                        for (final group in MyReservationsViewModel.groups)
                          AppPillOption(
                            value: group,
                            label: reservationGroupLabel(group),
                          ),
                      ],
                      selected: _viewModel.group,
                      onSelected: _viewModel.selectGroup,
                    ),
                    if (_viewModel.canFilter) ...[
                      const SizedBox(height: AppSpacing.lg),
                      MyReservationsFilters(viewModel: _viewModel),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    _buildGroup(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The group on show, in the one of its four states it is in.
  Widget _buildGroup() {
    final errorMessage = _viewModel.errorMessage;
    final reservations = _viewModel.reservations;

    if (_viewModel.isLoading) {
      return const AppSkeletonList(
        key: Key('reservations_loading'),
        itemHeight: _skeletonHeight,
      );
    }
    if (errorMessage != null) {
      return AppErrorState(
        key: const Key('reservations_error'),
        message: errorMessage,
        onRetry: _viewModel.load,
      );
    }
    if (reservations.isEmpty) return _buildWithoutReservations();

    final loadMoreError = _viewModel.loadMoreErrorMessage;

    return Column(
      key: const Key('reservations_list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        for (final reservation in reservations)
          ReservationCard(
            // A row keeps its own payment panel when more rows arrive.
            key: ValueKey<int>(reservation.id),
            reservation: reservation,
            onOpen: () => _openReservation(reservation.id),
            payment: _viewModel.paymentOf(reservation),
          ),
        if (loadMoreError != null)
          AppNotice(
            key: const Key('reservations_more_error'),
            type: AppNoticeType.error,
            message: loadMoreError,
          ),
        if (_viewModel.hasMore)
          Center(
            child: AppButton.secondary(
              key: const Key('reservations_more'),
              label: 'Ver más',
              isLoading: _viewModel.isLoadingMore,
              onPressed: _viewModel.loadMore,
            ),
          ),
      ],
    );
  }

  /// The group has nothing to show, because it is empty or because no
  /// reservation matches the filters: which of the two, and the way to the
  /// packages.
  Widget _buildWithoutReservations() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _viewModel.isFiltered
            ? const AppEmptyState(
                key: Key('reservations_no_results'),
                icon: Icons.search_off_outlined,
                message: 'Ninguna de tus reservas coincide con estos filtros.',
              )
            : AppEmptyState(
                key: const Key('reservations_empty'),
                icon: Icons.event_outlined,
                message: _emptyMessage(_viewModel.group),
              ),
        AppButton.secondary(
          key: const Key('reservations_browse'),
          label: 'Ver todas las experiencias',
          onPressed: _openCatalog,
        ),
      ],
    );
  }

  /// What a group without reservations says. It speaks of the group and
  /// not of the account: the other groups may have some.
  String _emptyMessage(String group) => switch (group) {
    'upcoming' => 'No tienes reservas próximas.',
    'past' => 'No tienes reservas pasadas.',
    'cancelled' => 'No tienes reservas canceladas.',
    'expired' => 'No tienes reservas vencidas.',
    'all' => 'Todavía no tienes reservas.',
    _ => 'No tienes reservas en este grupo.',
  };
}
