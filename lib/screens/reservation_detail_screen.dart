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
import '../widgets/reservations/cancel_section.dart';
import '../widgets/reservations/payment_panel.dart';
import '../widgets/reservations/reservation_card.dart';

/// The page of one reservation of a tourist, with an address of its own:
/// its state, what was booked, its payments, the way to cancel it (ADR-0013)
/// and, while it waits for its payment, the way to pay it. It is also where
/// the payment page comes back to, with the transaction in the address
/// (ADR-0010), and what takes the place of the page that confirms a
/// reservation once it is created, to take the tourist to pay it (ADR-0012).
///
/// It has five states: the reservation, placeholders while it is asked for,
/// the error with a way to try again, that the account has no such
/// reservation, with the way to the list, and that nobody is signed in,
/// with the way to the sign-in. In all of them the arrow at the top left
/// goes back to the list, the parent of this page, or to the cover without
/// a session.
///
/// From 900 px what has to do with paying goes beside the reservation;
/// below, under it, and over it for whoever has just come back from paying.
/// What has to do with cancelling goes under the reservation from 900 px,
/// and at the end of the page below.
/// A reservation without payments says nothing about them, also when it is
/// confirmed: the API may not have any to show.
class ReservationDetailScreen extends StatefulWidget {
  /// Creates the page of the reservation [reservationId].
  const ReservationDetailScreen({
    super.key,
    required this.reservationId,
    this.returnedTransactionId,
    this.newReservation,
    this.reservationService,
    this.urlOpenerService,
    this.sessionService,
  });

  /// The id the address carries.
  final int reservationId;

  /// The transaction the address carries when the payment page came back to
  /// it, or `null`.
  final String? returnedTransactionId;

  /// The reservation, when it was created just before opening this page, or
  /// `null`. The page shows it without asking for it, and takes the tourist
  /// to pay it once, when it opens.
  final Reservation? newReservation;

  /// Brings the reservation and asks for its payment; a test may pass its
  /// own.
  final ReservationService? reservationService;

  /// Opens the payment page; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  /// The session the page asks for and the frame shows in the bar; a test
  /// may pass its own.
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

  late ReservationDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final newReservation = widget.newReservation;
    _viewModel = _startViewModel(newReservation: newReservation);
    // The tap that confirmed the reservation is also the one that pays it.
    if (newReservation != null) _viewModel.pay();
  }

  /// Coming back with another transaction while the page is open starts it
  /// over. Losing the one it had does not: it was spent by paying again.
  @override
  void didUpdateWidget(ReservationDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final transactionId = widget.returnedTransactionId;
    if (transactionId == null ||
        transactionId == oldWidget.returnedTransactionId) {
      return;
    }
    _viewModel.dispose();
    _viewModel = _startViewModel();
  }

  /// The ViewModel of the address of the page, already asking for the
  /// reservation unless it is the [newReservation].
  ReservationDetailViewModel _startViewModel({Reservation? newReservation}) =>
      ReservationDetailViewModel(
        widget.reservationService ?? ReservationService(),
        widget.urlOpenerService ?? UrlOpenerService(),
        widget.sessionService ?? SessionService.shared,
        reservationId: widget.reservationId,
        returnedTransactionId: widget.returnedTransactionId,
        newReservation: newReservation,
      )..load();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  /// Goes back to the list, the parent of this page, whatever page the
  /// person came from. Without a session the guard of the addresses takes
  /// them to the cover instead.
  void _openList() => context.go(AppRoutes.myReservations);

  /// Opens the sign-in over this page, which follows the session by itself:
  /// nothing is done with what the sign-in gives back.
  void _openSignIn() => context.push(AppRoutes.login);

  /// Takes the tourist to pay. The transaction they came back with leaves
  /// the address first, in the same entry of the history of the browser, so
  /// going back from the payment page does not tell of an old one.
  void _pay() {
    if (_viewModel.isCancelling) return;
    if (widget.returnedTransactionId != null) {
      Router.neglect(
        context,
        () => context.go(AppRoutes.reservation(widget.reservationId)),
      );
    }
    _viewModel.pay();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      // The back button of Android closes this page without asking the guard
      // for the list below, which needs a session: without one it goes the
      // way of the arrow.
      builder: (context, child) => PopScope(
        canPop: !_viewModel.needsSignIn,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _openList();
        },
        child: child!,
      ),
      child: _buildPage(),
    );
  }

  Widget _buildPage() {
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

    if (_viewModel.needsSignIn) return _buildSignIn();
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

  /// Nobody is signed in: whose session it takes, and the way to it.
  Widget _buildSignIn() {
    return Column(
      key: const Key('reservation_needs_sign_in'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppEmptyState(
          icon: Icons.person_outlined,
          message:
              'Inicia sesión con la cuenta que hizo esta reserva para ver '
              'cómo va.',
        ),
        AppButton.primary(
          key: const Key('reservation_sign_in'),
          label: 'Iniciar sesión',
          onPressed: _openSignIn,
        ),
      ],
    );
  }

  Widget _buildReservation(BuildContext context, Reservation reservation) {
    final payment = _viewModel.payment;
    final payments = _viewModel.payments;
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final cancelling = CancelSection(viewModel: _viewModel, expand: !isDesktop);
    final Widget data = isDesktop
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _ReservationData(reservation: reservation),
              cancelling,
            ],
          )
        : _ReservationData(reservation: reservation);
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
        else if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: data),
              const SizedBox(width: AppSpacing.xl),
              SizedBox(width: _paymentColumnWidth, child: paying),
            ],
          )
        else ...[
          // Whoever comes back from paying looks for what became of it.
          _viewModel.hasReturnedFromPaying ? paying : data,
          const SizedBox(height: AppSpacing.md),
          _viewModel.hasReturnedFromPaying ? data : paying,
        ],
        if (!isDesktop) cancelling,
      ],
    );
  }

  /// What the page is called when the API sent no name of the package.
  static const String _unnamedPackage = 'Tu reserva';

  /// What has to do with paying: the panel of a reservation that waits for
  /// its payment or that the person has just come back from paying, and the
  /// payments the API has.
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
            child: PaymentPanel(viewModel: payment, onPay: _pay),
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
