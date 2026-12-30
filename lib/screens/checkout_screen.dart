import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../app_router.dart';
import '../models/reservation_model.dart';
import '../models/tourist_service_model.dart';
import '../services/catalog_service.dart';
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
import '../view_models/checkout_viewmodel.dart';
import '../view_models/details_viewmodel.dart';
import '../widgets/catalog/package_unavailable.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_button.dart';
import '../widgets/common/app_card.dart';
import '../widgets/common/app_content.dart';
import '../widgets/common/app_error_state.dart';
import '../widgets/common/app_notice.dart';
import '../widgets/common/app_photo.dart';
import '../widgets/common/app_shell.dart';
import '../widgets/common/app_skeleton.dart';
import '../widgets/reservations/payment_panel.dart';

/// The page that confirms the reservation of one package for one day and
/// takes the tourist to pay it, with an address of its own.
///
/// It shows what is being booked on one side and a single way forward on
/// the other. One tap creates the reservation and opens the payment page
/// (ADR-0010); what it costs and how long there is to pay are read before
/// it. On a phone the summary goes first and the action under it, as wide as
/// the page.
///
/// When the API turns the booking down and the tourist has a reservation
/// without paying, the only way forward is that reservation: no other day
/// would work.
///
/// Like the page of its package, it has four states: the page, placeholders
/// while the catalog is asked for the package, the error with a way to try
/// again, and the package that is not available. The arrow at the top left
/// goes back to the package, which is also where another day is chosen.
class CheckoutScreen extends StatefulWidget {
  /// Creates the page that books the package [serviceId] for [day]. The
  /// page of the package hands over the [service] it already has; without
  /// it this page asks for the catalog.
  const CheckoutScreen({
    super.key,
    required this.serviceId,
    required this.day,
    this.service,
    this.catalogService,
    this.reservationService,
    this.urlOpenerService,
    this.sessionService,
  });

  /// The id the address carries.
  final int serviceId;

  /// The day to book, which the address carries.
  final DateTime day;

  /// The package, when whoever navigated here already had it.
  final TouristService? service;

  /// Brings the package; a test may pass its own.
  final CatalogService? catalogService;

  /// Books and asks for the payment; a test may pass its own.
  final ReservationService? reservationService;

  /// Opens the payment page; a test may pass its own.
  final UrlOpenerService? urlOpenerService;

  /// The session the frame shows in the bar; a test may pass its own.
  final SessionService? sessionService;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  /// Width of the column of the summary from 900 px.
  static const double _summaryColumnWidth = 400;

  /// Height of the placeholders that stand for the summary and the action.
  static const double _skeletonHeight = 160;

  /// The package: this page only asks it for the catalog, not for its days.
  late final DetailsViewModel _packageViewModel;
  late final CheckoutViewModel _viewModel;
  late final Listenable _state;

  @override
  void initState() {
    super.initState();
    _packageViewModel = DetailsViewModel(
      widget.catalogService ?? CatalogService(),
      serviceId: widget.serviceId,
      service: widget.service,
    );
    _viewModel = CheckoutViewModel(
      widget.reservationService ?? ReservationService(),
      widget.urlOpenerService ?? UrlOpenerService(),
      serviceId: widget.serviceId,
      day: widget.day,
    );
    _state = Listenable.merge([_packageViewModel, _viewModel]);
    if (_packageViewModel.service == null) _packageViewModel.loadPackage();
  }

  @override
  void dispose() {
    _packageViewModel.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  /// Goes back to the page of the package, the parent of this one, handing
  /// the package over. It is where another day is chosen.
  void _openPackage() {
    context.go(
      AppRoutes.package(widget.serviceId),
      extra: _packageViewModel.service,
    );
  }

  /// Opens the page of the reservation the tourist has without paying,
  /// where it can be paid.
  void _openReservation(int reservationId) =>
      context.go(AppRoutes.reservation(reservationId));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) => AppShell(
        sessionService: widget.sessionService,
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // The way back stays at the top whatever the page has to
                // show under it.
                AppContent(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppBackButton(
                        key: const Key('checkout_back'),
                        onPressed: _openPackage,
                      ),
                    ),
                  ),
                ),
                _buildState(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildState(BuildContext context) {
    final service = _packageViewModel.service;
    final errorMessage = _packageViewModel.errorMessage;

    if (service == null) {
      if (errorMessage != null) {
        return AppContent(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.section),
            child: AppErrorState(
              message: errorMessage,
              onRetry: _packageViewModel.loadPackage,
            ),
          ),
        );
      }
      if (_packageViewModel.isUnavailable) return const PackageUnavailable();
      return const AppContent(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
          child: AppSkeletonList(itemHeight: _skeletonHeight, count: 2),
        ),
      );
    }

    final reservation = _viewModel.reservation;
    final title = Semantics(
      header: true,
      child: Text(
        reservation == null ? 'Confirma tu reserva' : 'Tu reserva',
        key: const Key('checkout_title'),
        style: AppTextStyles.h1,
      ),
    );
    final summary = _Summary(
      service: service,
      day: widget.day,
      reservation: reservation,
    );
    final action = _buildAction();

    return AppContent(
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.xxs,
          bottom: AppSpacing.section,
        ),
        child: ResponsiveHelper.isDesktop(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  title,
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The buttons keep the width of a form: as wide as
                      // the column they would read as banners.
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSizes.formMaxWidth,
                            ),
                            child: action,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.section),
                      SizedBox(width: _summaryColumnWidth, child: summary),
                    ],
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  title,
                  const SizedBox(height: AppSpacing.lg),
                  summary,
                  const SizedBox(height: AppSpacing.xl),
                  action,
                ],
              ),
      ),
    );
  }

  /// The single way forward. Before the reservation exists: the button that
  /// creates it and goes on to pay it; when the API asks to correct the day,
  /// the way to choose another one; when it turned the booking down and there
  /// is an unpaid reservation, what it said and the way to that one, and
  /// nothing else.
  /// Once the reservation exists: that it does, and the payment panel.
  Widget _buildAction() {
    final payment = _viewModel.payment;

    if (payment != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppNotice(
            key: Key('checkout_reservation_created'),
            type: AppNoticeType.success,
            message:
                'Tu reserva está creada. Si sales de aquí, la encuentras en '
                'Mis reservas.',
          ),
          const SizedBox(height: AppSpacing.lg),
          PaymentPanel(viewModel: payment),
        ],
      );
    }

    final errorMessage = _viewModel.errorMessage;
    final isConfirming = _viewModel.isConfirming;
    final unpaidReservation = _viewModel.unpaidReservation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (unpaidReservation == null) ...[
          const Text(
            'Al continuar creamos tu reserva y te llevamos a pagarla. '
            'Tienes 30 minutos: si no la pagas a tiempo, vence y la fecha '
            'queda libre.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (errorMessage != null) ...[
          AppNotice(
            key: const Key('checkout_error'),
            type: AppNoticeType.error,
            message: errorMessage,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (unpaidReservation != null)
          AppButton.primary(
            key: const Key('checkout_open_reservation'),
            label: 'Ver mi reserva',
            expand: true,
            onPressed: () => _openReservation(unpaidReservation.id),
          )
        else if (_viewModel.needsAnotherDate)
          // The same day would get the same answer: the only way forward
          // is another one.
          AppButton.primary(
            key: const Key('checkout_change_date'),
            label: _changeDateLabel,
            expand: true,
            onPressed: _openPackage,
          )
        else ...[
          AppButton.primary(
            key: const Key('checkout_confirm'),
            label: 'Confirmar y pagar',
            expand: true,
            isLoading: isConfirming,
            onPressed: _viewModel.confirm,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton.text(
            key: const Key('checkout_change_date'),
            label: _changeDateLabel,
            expand: true,
            onPressed: isConfirming ? null : _openPackage,
          ),
        ],
      ],
    );
  }

  /// What the way back to the calendar of the package says.
  static const String _changeDateLabel = 'Elegir otra fecha';
}

/// What is being booked: the package, the day, how many people it is for
/// and what it costs.
///
/// Before the reservation exists the total is the price of the package.
/// Once it exists, the total and the state are the ones of the reservation.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.service,
    required this.day,
    required this.reservation,
  });

  final TouristService service;
  final DateTime day;
  final Reservation? reservation;

  /// Size of the photo of the package beside its name.
  static const double _photoWidth = 96;
  static const double _photoHeight = 72;

  @override
  Widget build(BuildContext context) {
    final reservation = this.reservation;
    final people = partySizeLabel(reservation?.partySize ?? service.partySize);
    final category = categoryLabel(service.category);

    return AppCard(
      key: const Key('checkout_summary'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: AppRadii.card,
                child: SizedBox(
                  width: _photoWidth,
                  height: _photoHeight,
                  child: AppPhoto(url: service.primaryImageUrl),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (category.isNotEmpty)
                      Text(
                        category,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                    Text(
                      service.name,
                      key: const Key('checkout_package_name'),
                      style: AppTextStyles.h3,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          _SummaryRow(caption: 'Fecha', value: formatLongDate(day)),
          if (people != null) _SummaryRow(caption: 'Grupo', value: people),
          _SummaryRow(
            caption: 'Total',
            value: formatCop(reservation?.totalAmount ?? service.basePrice),
          ),
          if (reservation != null)
            _SummaryRow(
              key: const Key('checkout_status'),
              caption: 'Estado',
              value: reservationStatusLabel(reservation.status),
            ),
        ],
      ),
    );
  }
}

/// One line of the summary: what it is, at the left, and its value, at the
/// right. A screen reader says both at once.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({super.key, required this.caption, required this.value});

  final String caption;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              caption,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: AppTextStyles.bodyStrong,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
