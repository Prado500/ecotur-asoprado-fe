import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';
import '../services/user_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../view_models/admin_reservations_viewmodel.dart';
import '../widgets/admin/admin_data_field.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_day_field.dart';
import '../widgets/common/app_dropdown.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_pill_selector.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/common/app_top_bar.dart';
import '../widgets/reservations/reservation_card.dart';

/// The page with the reservations of every tourist, with an address of its
/// own: a group with all of them and one with the refunds that are still to
/// be made, both searched by name or e-mail and narrowed by filters.
///
/// It has its four states: placeholders while it loads, that there is
/// nothing (and whether that is because of the filters), the error with a way
/// to try again, and the reservations, one per row, 20 at a time.
///
/// The page of a reservation goes over this one, which stays mounted with its
/// search and its filters. When that page closes, the list is asked for
/// again: a refund may have been recorded there.
class AdminReservationsScreen extends StatefulWidget {
  /// Creates the page; a test may pass its own services.
  const AdminReservationsScreen({
    super.key,
    this.isInFront = true,
    this.reservationService,
    this.sessionService,
    this.urlOpenerService,
    this.userService,
  });

  /// Whether this is the page the person sees, and not the one under the
  /// page of a reservation. The list is asked for each time it comes to the
  /// front.
  final bool isInFront;

  /// Lists the reservations and the packages; a test may pass its own.
  final ReservationService? reservationService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  /// Opens the addresses of the foot; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  /// Brings the legal texts of the foot; a test may pass its own.
  final UserService? userService;

  @override
  State<AdminReservationsScreen> createState() =>
      _AdminReservationsScreenState();
}

class _AdminReservationsScreenState extends State<AdminReservationsScreen> {
  /// Height of a placeholder: about the one of a row on a desktop.
  static const double _skeletonHeight = 120;

  final TextEditingController _searchController = TextEditingController();

  late final AdminReservationsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminReservationsViewModel(
      widget.reservationService ?? ReservationService(),
    );
    if (widget.isInFront) _viewModel.refresh();
  }

  @override
  void didUpdateWidget(AdminReservationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isInFront && !oldWidget.isInFront) _viewModel.refresh();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    _viewModel.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      adminSection: AdminSection.reservations,
      sessionService: widget.sessionService,
      urlOpenerService: widget.urlOpenerService,
      userService: widget.userService,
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
                      child: const Text('Reservas', style: AppTextStyles.h1),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppPillSelector<AdminReservationGroup>(
                      key: const Key('admin_reservations_groups'),
                      options: const [
                        AppPillOption(
                          value: AdminReservationGroup.all,
                          label: 'Todas',
                        ),
                        AppPillOption(
                          value: AdminReservationGroup.pendingRefunds,
                          label: 'Devoluciones pendientes',
                        ),
                      ],
                      selected: _viewModel.group,
                      onSelected: _viewModel.selectGroup,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _Filters(
                      viewModel: _viewModel,
                      searchController: _searchController,
                      onClear: _clearFilters,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _buildList(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The list, in the one of its four states it is in.
  Widget _buildList() {
    final errorMessage = _viewModel.errorMessage;
    final reservations = _viewModel.reservations;

    if (_viewModel.isLoading) {
      return const AppSkeletonList(
        key: Key('admin_reservations_loading'),
        itemHeight: _skeletonHeight,
      );
    }
    if (errorMessage != null) {
      return AppErrorState(
        key: const Key('admin_reservations_error'),
        message: errorMessage,
        onRetry: _viewModel.refresh,
      );
    }
    if (reservations.isEmpty) return _buildWithoutReservations();

    final loadMoreError = _viewModel.loadMoreErrorMessage;

    return Column(
      key: const Key('admin_reservations_list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        for (final reservation in reservations)
          _ReservationRow(
            key: ValueKey<String>('admin_reservation_${reservation.id}'),
            reservation: reservation,
          ),
        if (loadMoreError != null)
          AppNotice(
            key: const Key('admin_reservations_more_error'),
            type: AppNoticeType.error,
            message: loadMoreError,
          ),
        if (_viewModel.hasMore)
          Center(
            child: AppButton.secondary(
              key: const Key('admin_reservations_more'),
              label: 'Ver más',
              isLoading: _viewModel.isLoadingMore,
              onPressed: _viewModel.loadMore,
            ),
          ),
      ],
    );
  }

  /// There is nothing to show: because of the filters, or because there is
  /// none in the group.
  Widget _buildWithoutReservations() {
    if (_viewModel.isFiltered) {
      return const AppEmptyState(
        key: Key('admin_reservations_no_results'),
        icon: Icons.search_off_outlined,
        message: 'Ninguna reserva coincide con estos filtros.',
      );
    }
    return switch (_viewModel.group) {
      AdminReservationGroup.all => const AppEmptyState(
        key: Key('admin_reservations_empty'),
        icon: Icons.event_outlined,
        message: 'Todavía no hay reservas.',
      ),
      AdminReservationGroup.pendingRefunds => const AppEmptyState(
        key: Key('admin_reservations_no_refunds'),
        icon: Icons.payments_outlined,
        message: 'No hay devoluciones pendientes.',
      ),
    };
  }
}

/// What narrows the list: the text to search by, the package, the state, the
/// range of days of the service and the order. From 900 px they go in two
/// rows; below, one under another.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.viewModel,
    required this.searchController,
    required this.onClear,
  });

  final AdminReservationsViewModel viewModel;

  /// Holds the text to search by.
  final TextEditingController searchController;

  /// Takes the text and every filter away.
  final VoidCallback onClear;

  /// Name of a package in its selector: one that is not on sale says why.
  String _packageLabel(PackageChoice package) {
    if (package.isDeleted) return '${package.name} (en la papelera)';
    if (!package.isAvailable) return '${package.name} (inactivo)';
    return package.name;
  }

  @override
  Widget build(BuildContext context) {
    final firstRow = [
      AppTextField(
        key: const Key('admin_reservations_search'),
        label: 'Buscar por nombre o correo',
        icon: Icons.search_outlined,
        controller: searchController,
        textInputAction: TextInputAction.search,
        inputFormatters: [
          LengthLimitingTextInputFormatter(
            AdminReservationsViewModel.maxSearchLength,
          ),
        ],
        onChanged: viewModel.search,
      ),
      if (viewModel.packages.isNotEmpty)
        AppDropdown<int?>(
          key: const Key('admin_reservations_package'),
          label: 'Paquete',
          initialValue: viewModel.packageId,
          items: [
            const AppDropdownItem(value: null, label: 'Todos los paquetes'),
            for (final package in viewModel.packages)
              AppDropdownItem(value: package.id, label: _packageLabel(package)),
          ],
          onChanged: viewModel.selectPackage,
        ),
      if (viewModel.canFilterByStatus)
        AppDropdown<String?>(
          key: const Key('admin_reservations_status'),
          label: 'Estado',
          initialValue: viewModel.status,
          items: [
            const AppDropdownItem(value: null, label: 'Todos los estados'),
            for (final status in AdminReservationsViewModel.statuses)
              AppDropdownItem(
                value: status,
                label: reservationStatusFilterLabel(status),
              ),
          ],
          onChanged: viewModel.selectStatus,
        ),
    ];
    final secondRow = [
      AppDayField(
        key: const Key('admin_reservations_date_from'),
        label: 'Desde',
        day: viewModel.dateFrom,
        otherEnd: viewModel.dateTo,
        firstDay: viewModel.firstFilterDay,
        lastDay: viewModel.lastFilterDay,
        isDayEnabled: viewModel.canStartOn,
        onDaySelected: viewModel.selectDateFrom,
      ),
      AppDayField(
        key: const Key('admin_reservations_date_to'),
        label: 'Hasta',
        day: viewModel.dateTo,
        otherEnd: viewModel.dateFrom,
        firstDay: viewModel.firstFilterDay,
        lastDay: viewModel.lastFilterDay,
        isDayEnabled: viewModel.canEndOn,
        onDaySelected: viewModel.selectDateTo,
      ),
      AppDropdown<String>(
        key: const Key('admin_reservations_sort'),
        label: 'Orden',
        initialValue: viewModel.sort,
        items: const [
          AppDropdownItem(
            value: AdminReservationsViewModel.newestSort,
            label: 'Más recientes',
          ),
          AppDropdownItem(
            value: AdminReservationsViewModel.serviceDaySort,
            label: 'Fecha de la visita',
          ),
        ],
        onChanged: viewModel.selectSort,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        if (ResponsiveHelper.isDesktop(context))
          for (final row in [firstRow, secondRow])
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [for (final filter in row) Expanded(child: filter)],
            )
        else ...[...firstRow, ...secondRow],
        if (viewModel.canClearFilters)
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton.text(
              key: const Key('admin_reservations_clear_filters'),
              label: 'Quitar filtros',
              icon: Icons.close_outlined,
              onPressed: onClear,
            ),
          ),
      ],
    );
  }
}

/// One reservation of the list. A tap opens its page.
///
/// On a desktop its values go in line, in columns that are the same in every
/// row; on a phone, and on a desktop whose text is too large for columns, one
/// under another.
class _ReservationRow extends StatelessWidget {
  const _ReservationRow({super.key, required this.reservation});

  final Reservation reservation;

  /// How much larger than usual the text of the system can be for the
  /// columns to hold a whole amount at 900 px.
  static const double _maxInLineTextScale = 1.3;

  /// What the row is called when the API sent no name of the package.
  static const String _unnamedPackage = 'Reserva';

  @override
  Widget build(BuildContext context) {
    final createdAt = reservation.createdAt;
    final isInLine =
        ResponsiveHelper.isDesktop(context) &&
        MediaQuery.textScalerOf(context).scale(1) <= _maxInLineTextScale;

    final status = _Status(reservation: reservation);
    final tourist = _Tourist(reservation: reservation);
    final package = AdminDataField(
      caption: 'Paquete',
      value: reservation.serviceName ?? _unnamedPackage,
      detail: partySizeLabel(reservation.partySize),
    );
    final day = AdminDataField(
      caption: 'Fecha de la visita',
      value: formatLongDate(reservation.reservationDate),
    );
    final total = AdminDataField(
      caption: 'Total',
      value: formatCop(reservation.totalAmount),
    );
    final booked = createdAt == null
        ? null
        : AdminDataField(
            caption: 'Reservada el',
            value: momentLabel(createdAt),
          );

    return Semantics(
      button: true,
      child: AppCard(
        onTap: () => context.go(AppRoutes.adminReservation(reservation.id)),
        child: isInLine
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Expanded(flex: 3, child: tourist),
                  Expanded(flex: 3, child: package),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.xs,
                      children: [day, ?booked],
                    ),
                  ),
                  Expanded(flex: 2, child: total),
                  Expanded(flex: 3, child: status),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [
                  status,
                  tourist,
                  package,
                  // Side by side where they fit whole.
                  Wrap(
                    spacing: AppSpacing.xl,
                    runSpacing: AppSpacing.sm,
                    children: [day, total, ?booked],
                  ),
                ],
              ),
      ),
    );
  }
}

/// Who booked: the name and the e-mail. A long one ends in dots, and is whole
/// on the page of the reservation.
class _Tourist extends StatelessWidget {
  const _Tourist({required this.reservation});

  final Reservation reservation;

  static const int _nameMaxLines = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          reservation.touristName,
          maxLines: _nameMaxLines,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyStrong,
        ),
        Text(
          reservation.email ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        ),
      ],
    );
  }
}

/// The state of the reservation and, under it, what an administrator should
/// see without opening it: its refund, and that the account is in the bin.
class _Status extends StatelessWidget {
  const _Status({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xxs,
      children: [
        ReservationStatusBadge(status: reservation.status),
        if (reservation.hasPendingRefund)
          _Mark(
            icon: Icons.payments_outlined,
            color: AppColors.actionText,
            label:
                'Devolución pendiente: '
                '${formatCop(reservation.refundAmount ?? 0)}',
          )
        else if (reservation.refundedAt != null)
          const _Mark(
            icon: Icons.check_outlined,
            color: AppColors.positive,
            label: 'Devolución hecha',
          ),
        if (reservation.touristDeletedAt != null)
          const _Mark(
            icon: Icons.person_off_outlined,
            color: AppColors.inkMuted,
            label: 'Cuenta eliminada',
          ),
      ],
    );
  }
}

/// A short line with an icon of its own, like the one of the state.
class _Mark extends StatelessWidget {
  const _Mark({required this.icon, required this.color, required this.label});

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppSizes.iconSmall, color: color),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            label,
            style: AppTextStyles.labelStrong.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
