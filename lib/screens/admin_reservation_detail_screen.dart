import 'package:flutter/material.dart';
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
import '../view_models/admin_reservation_detail_viewmodel.dart';
import '../widgets/admin/admin_data_field.dart';
import '../widgets/admin/refund_section.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/common/app_top_bar.dart';
import '../widgets/reservations/reservation_card.dart';

/// The page of one reservation for an administrator, with an address of its
/// own: who booked it and what, its refund, every payment and its history.
///
/// It has four states: the reservation, placeholders while it is asked for,
/// the error with a way to try again, and that there is no such reservation,
/// with the way to the list. In all of them the arrow goes back to the list.
///
/// From 900 px the refund and the payments go beside the reservation and its
/// history. Below, everything goes in one column, the refund before the
/// payments: it is what there is to do here.
class AdminReservationDetailScreen extends StatefulWidget {
  /// Creates the page of the reservation [reservationId]; a test may pass
  /// its own services.
  const AdminReservationDetailScreen({
    super.key,
    required this.reservationId,
    this.reservationService,
    this.sessionService,
    this.urlOpenerService,
    this.userService,
  });

  /// The id the address carries.
  final int reservationId;

  /// Brings the reservation and records its refund; a test may pass its own.
  final ReservationService? reservationService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  /// Opens the addresses of the foot; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  /// Brings the legal texts of the foot; a test may pass its own.
  final UserService? userService;

  @override
  State<AdminReservationDetailScreen> createState() =>
      _AdminReservationDetailScreenState();
}

class _AdminReservationDetailScreenState
    extends State<AdminReservationDetailScreen> {
  /// Width of the column of the refund and the payments from 900 px.
  static const double _sideColumnWidth = 400;

  /// Height of the placeholders that stand for the parts of the page.
  static const double _skeletonHeight = 200;

  /// Keeps what was typed in the refund when the window changes from one
  /// layout to the other.
  final GlobalKey _refundKey = GlobalKey();

  late final AdminReservationDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminReservationDetailViewModel(
      widget.reservationService ?? ReservationService(),
      reservationId: widget.reservationId,
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Goes back to the list, the parent of this page, whatever page the
  /// person came from.
  void _openList() => context.go(AppRoutes.adminReservations);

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
                top: AppSpacing.xs,
                bottom: AppSpacing.section,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppBackButton(
                      key: const Key('admin_reservation_back'),
                      onPressed: _openList,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  ListenableBuilder(
                    listenable: _viewModel,
                    builder: (context, _) => _buildState(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildState(BuildContext context) {
    final reservation = _viewModel.reservation;
    final errorMessage = _viewModel.errorMessage;

    if (reservation != null) return _buildReservation(context, reservation);
    if (errorMessage != null) {
      return AppErrorState(
        key: const Key('admin_reservation_error'),
        message: errorMessage,
        onRetry: _viewModel.load,
      );
    }
    if (_viewModel.isNotFound) {
      return Column(
        key: const Key('admin_reservation_not_found'),
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppEmptyState(
            icon: Icons.search_off_outlined,
            message: 'No encontramos esta reserva.',
          ),
          AppButton.secondary(
            key: const Key('admin_reservation_open_list'),
            label: 'Ir a Reservas',
            onPressed: _openList,
          ),
        ],
      );
    }
    return const AppSkeletonList(
      key: Key('admin_reservation_loading'),
      itemHeight: _skeletonHeight,
      count: 2,
    );
  }

  Widget _buildReservation(BuildContext context, Reservation reservation) {
    final data = _ReservationData(reservation: reservation);
    final refund = _viewModel.hasRefundToTell
        ? RefundSection(key: _refundKey, viewModel: _viewModel)
        : null;
    final payments = _viewModel.payments.isEmpty
        ? null
        : _Payments(payments: _viewModel.payments);
    final history = _History(viewModel: _viewModel);

    return Column(
      key: const Key('admin_reservation_detail'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReservationStatusBadge(
          key: const Key('admin_reservation_status'),
          status: reservation.status,
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            reservation.serviceName ?? _unnamedPackage,
            style: AppTextStyles.h1,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (ResponsiveHelper.isDesktop(context))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xl,
            children: [
              Expanded(child: _column([data, history])),
              if (refund != null || payments != null)
                SizedBox(
                  width: _sideColumnWidth,
                  child: _column([?refund, ?payments]),
                ),
            ],
          )
        else
          _column([data, ?refund, ?payments, history]),
      ],
    );
  }

  /// What the page is called when the API sent no name of the package.
  static const String _unnamedPackage = 'Reserva';

  Widget _column(List<Widget> parts) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.md,
    children: parts,
  );
}

/// One part of the page: a card with its title and what it holds.
class _Part extends StatelessWidget {
  const _Part({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Semantics(header: true, child: Text(title, style: AppTextStyles.h3)),
          ...children,
        ],
      ),
    );
  }
}

/// Who booked and what: everything a row of the list says, and the cédula.
class _ReservationData extends StatelessWidget {
  const _ReservationData({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final email = reservation.email;
    final cedula = reservation.cedula;
    final people = partySizeLabel(reservation.partySize);
    final createdAt = reservation.createdAt;

    return _Part(
      key: const Key('admin_reservation_data'),
      title: 'Datos de la reserva',
      children: [
        AdminDataField(
          caption: 'Turista',
          value: reservation.touristName,
          detail: reservation.touristDeletedAt == null
              ? null
              : 'Cuenta eliminada',
        ),
        if (email != null) AdminDataField(caption: 'Correo', value: email),
        if (cedula != null) AdminDataField(caption: 'Cédula', value: cedula),
        AdminDataField(
          caption: 'Fecha de la visita',
          value: formatLongDate(reservation.reservationDate),
        ),
        if (people != null) AdminDataField(caption: 'Grupo', value: people),
        AdminDataField(
          caption: 'Total',
          value: formatCop(reservation.totalAmount),
        ),
        if (createdAt != null)
          AdminDataField(
            caption: 'Reservada el',
            value: momentLabel(createdAt),
          ),
      ],
    );
  }
}

/// Every payment of the reservation, also the ones that were not approved
/// and the one without an outcome.
class _Payments extends StatelessWidget {
  const _Payments({required this.payments});

  final List<AdminPayment> payments;

  @override
  Widget build(BuildContext context) {
    return _Part(
      key: const Key('admin_reservation_payments'),
      title: payments.length == 1 ? 'Pago' : 'Pagos',
      children: [
        for (final (index, payment) in payments.indexed) ...[
          if (index > 0) const Divider(),
          _Payment(key: ValueKey<int>(payment.id), payment: payment),
        ],
      ],
    );
  }
}

/// One payment of [_Payments]. Its date is the one of its outcome or, while
/// it has none, the one it was started on.
class _Payment extends StatelessWidget {
  const _Payment({super.key, required this.payment});

  final AdminPayment payment;

  @override
  Widget build(BuildContext context) {
    final date = payment.settledAt ?? payment.createdAt;
    final method = payment.paymentMethod;
    final transactionId = payment.gatewayTransactionId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        _PaymentOutcome(status: payment.status),
        AdminDataField(caption: 'Valor', value: formatCop(payment.amount)),
        if (date != null)
          AdminDataField(caption: 'Fecha', value: momentLabel(date)),
        AdminDataField(caption: 'Referencia', value: payment.reference),
        if (method != null)
          AdminDataField(caption: 'Medio de pago', value: method),
        if (transactionId != null)
          AdminDataField(
            caption: 'Número de la pasarela',
            value: transactionId,
          ),
        if (payment.refundDue)
          const AppNotice(
            key: Key('admin_payment_refund_due'),
            message:
                'Este pago se debe entero. Por ahora, su devolución no se '
                'puede registrar aquí.',
          ),
      ],
    );
  }
}

/// How a payment ended, in words and with an icon of its own: the colour is
/// never the only signal.
class _PaymentOutcome extends StatelessWidget {
  const _PaymentOutcome({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (status) {
      'pending' => (Icons.schedule_outlined, AppColors.info),
      'approved' => (Icons.check_circle_outlined, AppColors.positive),
      'declined' => (Icons.cancel_outlined, AppColors.danger),
      'voided' => (Icons.block_outlined, AppColors.inkMuted),
      'error' => (Icons.error_outlined, AppColors.danger),
      _ => (Icons.info_outlined, AppColors.inkMuted),
    };

    return Row(
      children: [
        Icon(icon, size: AppSizes.icon, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            paymentStatusLabel(status),
            style: AppTextStyles.bodyStrong.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// What happened to the reservation and to its payments, the last change
/// first: three of them, and the rest when the person asks for it.
class _History extends StatelessWidget {
  const _History({required this.viewModel});

  final AdminReservationDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return _Part(
      key: const Key('admin_reservation_history'),
      title: 'Historial',
      children: [
        for (final change in viewModel.history)
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(change.what, style: AppTextStyles.bodyStrong),
                Text(
                  '${momentLabel(change.when)} · ${change.who}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        if (viewModel.hasMoreHistory)
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton.text(
              key: const Key('admin_reservation_whole_history'),
              label: 'Ver todo',
              onPressed: viewModel.showWholeHistory,
            ),
          ),
      ],
    );
  }
}
