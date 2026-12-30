import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';
import '../services/session_service.dart';
import '../services/url_opener_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_style.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import '../utils/labels.dart';
import '../utils/responsive_helper.dart';
import '../view_models/payment_viewmodel.dart';
import '../view_models/reservation_detail_viewmodel.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_empty_state.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/reservations/payment_panel.dart';
import '../widgets/reservations/reservation_card.dart';

/// The page of one reservation of the tourist who is signed in, with an
/// address of its own: its state, what was booked, its payments and, while
/// it waits for one, the way to pay it.
///
/// It has four states: the reservation, placeholders while it is asked for,
/// the error with a way to try again, and that the account has no such
/// reservation, with the way to the list. In all four the arrow at the top
/// left goes back to the list, the parent of this page.
///
/// From 900 px what has to do with paying goes beside the reservation;
/// below, under it. A reservation without payments says nothing about them,
/// also when it is confirmed: the API may not have any to show.
class ReservationDetailScreen extends StatefulWidget {
  /// Creates the page of the reservation [reservationId].
  const ReservationDetailScreen({
    super.key,
    required this.reservationId,
    this.reservationService,
    this.urlOpenerService,
    this.sessionService,
  });

  /// The id the address carries.
  final int reservationId;

  /// Brings the reservation and asks for its payment; a test may pass its
  /// own.
  final ReservationService? reservationService;

  /// Opens the payment page; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  @override
  State<ReservationDetailScreen> createState() =>
      _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  /// Width of the column of the payment from 900 px.
  static const double _paymentColumnWidth = 400;

  /// Height of the placeholders that stand for the reservation and for its
  /// payment.
  static const double _skeletonHeight = 200;

  late final ReservationDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ReservationDetailViewModel(
      widget.reservationService ?? ReservationService(),
      widget.urlOpenerService ?? UrlOpenerService(),
      reservationId: widget.reservationId,
    );
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Goes back to the list, the parent of this page, whatever page the
  /// person came from.
  void _openList() => context.go(AppRoutes.myReservations);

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
                      key: const Key('reservation_back'),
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
        key: const Key('reservation_error'),
        message: errorMessage,
        onRetry: _viewModel.load,
      );
    }
    if (_viewModel.isNotFound) {
      return Column(
        key: const Key('reservation_not_found'),
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppEmptyState(
            icon: Icons.search_off_outlined,
            message: 'No encontramos esta reserva en tu cuenta.',
          ),
          AppButton.secondary(
            key: const Key('reservation_open_list'),
            label: 'Ir a Mis reservas',
            onPressed: _openList,
          ),
        ],
      );
    }
    return const AppSkeletonList(
      key: Key('reservation_loading'),
      itemHeight: _skeletonHeight,
      count: 2,
    );
  }

  Widget _buildReservation(BuildContext context, Reservation reservation) {
    final payment = _viewModel.payment;
    final payments = _viewModel.payments;
    final data = _ReservationData(reservation: reservation);
    final paying = payment == null && payments.isEmpty
        ? null
        : _buildPaying(payment, payments);

    return Column(
      key: const Key('reservation_detail'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReservationStatusBadge(
          key: const Key('reservation_status'),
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
        if (paying == null)
          data
        else if (ResponsiveHelper.isDesktop(context))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: data),
              const SizedBox(width: AppSpacing.xl),
              SizedBox(width: _paymentColumnWidth, child: paying),
            ],
          )
        else ...[
          data,
          const SizedBox(height: AppSpacing.md),
          paying,
        ],
      ],
    );
  }

  /// What the page is called when the API sent no name of the package.
  static const String _unnamedPackage = 'Tu reserva';

  /// What has to do with paying: the panel of a reservation that waits for
  /// its payment, and the payments the API has.
  Widget _buildPaying(
    PaymentViewModel? payment,
    List<ReservationPayment> payments,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        if (payment != null)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: PaymentPanel(viewModel: payment),
          ),
        if (payments.isNotEmpty) _Payments(payments: payments),
      ],
    );
  }
}

/// What was booked: the day, how many people it is for, what it costs and
/// when it was booked.
class _ReservationData extends StatelessWidget {
  const _ReservationData({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final people = partySizeLabel(reservation.partySize);
    final createdAt = reservation.createdAt;

    return AppCard(
      key: const Key('reservation_data'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          _DataField(
            caption: 'Fecha de la visita',
            value: formatLongDate(reservation.reservationDate),
          ),
          if (people != null) _DataField(caption: 'Grupo', value: people),
          _DataField(
            caption: 'Total',
            value: formatCop(reservation.totalAmount),
          ),
          if (createdAt != null)
            _DataField(caption: 'Reservada el', value: momentLabel(createdAt)),
        ],
      ),
    );
  }
}

/// The payments the API has for the reservation: the reference of each one,
/// when it was settled if the API says it, and whether the money is waiting
/// to be given back.
class _Payments extends StatelessWidget {
  const _Payments({required this.payments});

  final List<ReservationPayment> payments;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: const Key('reservation_payments'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Semantics(
            header: true,
            child: Text(
              payments.length == 1 ? 'Pago' : 'Pagos',
              style: AppTextStyles.h3,
            ),
          ),
          for (final (index, payment) in payments.indexed) ...[
            if (index > 0) const Divider(),
            _Payment(payment: payment),
          ],
        ],
      ),
    );
  }
}

/// One payment of [_Payments].
class _Payment extends StatelessWidget {
  const _Payment({required this.payment});

  final ReservationPayment payment;

  @override
  Widget build(BuildContext context) {
    final settledAt = payment.settledAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [
        _DataField(caption: 'Referencia', value: payment.reference),
        if (settledAt != null)
          _DataField(caption: 'Fecha del pago', value: momentLabel(settledAt)),
        if (payment.refundDue)
          const AppNotice(
            key: Key('payment_refund_due'),
            message:
                'Recibimos este pago y está pendiente de devolución. La '
                'devolución la hace ASOPRADO por fuera de esta aplicación.',
          ),
      ],
    );
  }
}

/// One value: what it is, above, and the value below, so a long one has the
/// whole width. A screen reader says both at once.
class _DataField extends StatelessWidget {
  const _DataField({required this.caption, required this.value});

  final String caption;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            caption,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          Text(value, style: AppTextStyles.bodyStrong),
        ],
      ),
    );
  }
}
