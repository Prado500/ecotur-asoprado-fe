import 'package:flutter/material.dart';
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

/// The page with the reservations of the tourist who is signed in, with an
/// address of its own.
///
/// It shows one of the four groups of the API at a time, the upcoming ones
/// first, and each group has its four states: placeholders while it loads,
/// that it has none, the error with a way to try again, and its
/// reservations, one per row, 20 at a time. A reservation that waits for its
/// payment can be paid from here.
class MyReservationsScreen extends StatefulWidget {
  /// Creates the page; a test may pass its own services.
  const MyReservationsScreen({
    super.key,
    this.reservationService,
    this.urlOpenerService,
    this.sessionService,
  });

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
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      sessionService: widget.sessionService,
      urlOpenerService: widget.urlOpenerService,
      slivers: [
        SliverToBoxAdapter(
          child: AppContent(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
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
    if (reservations.isEmpty) {
      return AppEmptyState(
        key: const Key('reservations_empty'),
        icon: Icons.event_outlined,
        message: _emptyMessage(_viewModel.group),
      );
    }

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

  /// What a group without reservations says. It speaks of the group and
  /// not of the account: the other groups may have some.
  String _emptyMessage(String group) => switch (group) {
    'upcoming' => 'No tienes reservas próximas.',
    'past' => 'No tienes reservas pasadas.',
    'cancelled' => 'No tienes reservas canceladas.',
    'expired' => 'No tienes reservas vencidas.',
    _ => 'No tienes reservas en este grupo.',
  };
}
