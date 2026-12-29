import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/date_formatter.dart';
import '../../utils/labels.dart';
import '../../view_models/payment_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_notice.dart';

/// What the button that opens the payment page says.
const String _openLabel = 'Ir a pagar';

/// A deadline of the API as a person reads it: its day and its local time
/// of day. The API gives the moment in UTC.
String _deadlineLabel(DateTime expiresAt) =>
    '${formatLongDate(expiresAt.toLocal())}, ${formatLocalTime(expiresAt)}';

/// Pays one reservation, in two steps: asking the API for the checkout and
/// opening the payment page (ADR-0006).
///
/// It paints the stage of its [PaymentViewModel]. With the checkout it shows
/// the amount, the deadline and one button, and that button opens the
/// payment page with the same tap. After that the application stays here and
/// says that the payment is being confirmed: what became of the reservation
/// is read from the API, when the person comes back to the application and
/// with a button, and it is never taken as paid for coming back.
///
/// A panel whose ViewModel has asked for nothing starts with a button that
/// asks for the checkout.
class PaymentPanel extends StatefulWidget {
  /// Creates the panel of the payment [viewModel] holds.
  const PaymentPanel({super.key, required this.viewModel});

  /// The state of the payment of one reservation.
  final PaymentViewModel viewModel;

  @override
  State<PaymentPanel> createState() => _PaymentPanelState();
}

class _PaymentPanelState extends State<PaymentPanel> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back from the payment page is the moment to ask what became
    // of the reservation; the ViewModel only asks while it waits for it.
    _lifecycle = AppLifecycleListener(
      onResume: () => widget.viewModel.refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: switch (widget.viewModel.stage) {
          PaymentStage.idle => _buildIdle(),
          PaymentStage.requesting => _buildRequesting(),
          PaymentStage.ready => _buildReady(),
          PaymentStage.failed => _buildFailed(),
          PaymentStage.notPayable => [
            AppNotice(
              key: const Key('payment_not_payable'),
              title: 'Esta reserva ya no se puede pagar',
              message: widget.viewModel.errorMessage ?? '',
            ),
          ],
          PaymentStage.notTheirs => [
            AppNotice(
              key: const Key('payment_not_theirs'),
              title: 'Esta reserva no está en tu cuenta',
              message: widget.viewModel.errorMessage ?? '',
            ),
          ],
          PaymentStage.confirming => _buildConfirming(),
          PaymentStage.settled => _buildSettled(),
        },
      ),
    );
  }

  /// Nothing asked for yet: what the reservation costs and the button that
  /// asks for its checkout.
  List<Widget> _buildIdle() {
    final viewModel = widget.viewModel;
    final reservation = viewModel.reservation;

    return [
      _AmountDue(
        amount: reservation.totalAmount,
        expiresAt: reservation.expiresAt,
      ),
      AppButton.primary(
        key: const Key('payment_request'),
        label: 'Pagar',
        expand: true,
        onPressed: viewModel.requestCheckout,
      ),
    ];
  }

  /// The checkout is on its way: the button that will open it holds its
  /// place.
  List<Widget> _buildRequesting() {
    return const [
      Text(
        'Estamos preparando tu pago.',
        key: Key('payment_requesting'),
        style: AppTextStyles.body,
      ),
      AppButton.primary(
        label: _openLabel,
        expand: true,
        isLoading: true,
        onPressed: null,
      ),
    ];
  }

  /// The checkout arrived: the amount, the deadline and the only button,
  /// which opens the payment page with the tap it gets.
  List<Widget> _buildReady() {
    final viewModel = widget.viewModel;

    return [
      _AmountDue(
        amount: viewModel.amount ?? viewModel.reservation.totalAmount,
        expiresAt: viewModel.expiresAt ?? viewModel.reservation.expiresAt,
      ),
      if (viewModel.openFailed) const _OpenFailedNotice(),
      AppButton.primary(
        key: const Key('payment_open'),
        label: _openLabel,
        icon: Icons.open_in_new_outlined,
        expand: true,
        isLoading: viewModel.isOpening,
        onPressed: viewModel.openCheckout,
      ),
      Text(
        'La página de pago se abre aparte. Cuando termines, vuelve aquí.',
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
      ),
    ];
  }

  /// Asking for the checkout failed: the reservation is still there, with
  /// what it costs and until when it can be paid, and only the checkout is
  /// asked for again.
  List<Widget> _buildFailed() {
    final viewModel = widget.viewModel;
    final reservation = viewModel.reservation;

    return [
      AppNotice(
        key: const Key('payment_failed'),
        type: AppNoticeType.error,
        title: 'No pudimos preparar el pago',
        message: viewModel.errorMessage ?? '',
      ),
      _AmountDue(
        amount: reservation.totalAmount,
        expiresAt: reservation.expiresAt,
      ),
      AppButton.primary(
        key: const Key('payment_retry'),
        label: 'Reintentar',
        icon: Icons.refresh_outlined,
        expand: true,
        onPressed: viewModel.requestCheckout,
      ),
    ];
  }

  /// The payment page was opened: the state the API last gave, a way to
  /// ask again and, while the reservation is pending, the way back to the
  /// payment page.
  List<Widget> _buildConfirming() {
    final viewModel = widget.viewModel;
    final refreshError = viewModel.refreshErrorMessage;

    return [
      const AppNotice(
        key: Key('payment_confirming'),
        title: 'Estamos confirmando tu pago',
        message:
            'Si ya pagaste, actualiza en un momento para ver el estado de '
            'tu reserva.',
      ),
      Text(
        'Estado de tu reserva: '
        '${reservationStatusLabel(viewModel.reservation.status)}',
        key: const Key('payment_status'),
        style: AppTextStyles.bodyStrong,
      ),
      if (refreshError != null)
        AppNotice(
          key: const Key('payment_refresh_failed'),
          type: AppNoticeType.error,
          message: refreshError,
        ),
      if (viewModel.openFailed) const _OpenFailedNotice(),
      AppButton.primary(
        key: const Key('payment_refresh'),
        label: 'Actualizar estado',
        icon: Icons.refresh_outlined,
        expand: true,
        isLoading: viewModel.isRefreshing,
        onPressed: viewModel.refresh,
      ),
      AppButton.secondary(
        key: const Key('payment_reopen'),
        label: 'Volver a la página de pago',
        icon: Icons.open_in_new_outlined,
        expand: true,
        isLoading: viewModel.isOpening,
        onPressed: viewModel.openCheckout,
      ),
    ];
  }

  /// The API said the reservation is no longer pending: the state it gave,
  /// in the words of the client, and nothing left to pay.
  List<Widget> _buildSettled() {
    final viewModel = widget.viewModel;
    final label = reservationStatusLabel(viewModel.reservation.status);

    return [
      viewModel.isConfirmed
          ? AppNotice(
              key: const Key('payment_confirmed'),
              type: AppNoticeType.success,
              title: label,
              message: 'Ya no tienes nada pendiente por pagar en esta reserva.',
            )
          : AppNotice(
              key: const Key('payment_closed'),
              title: label,
              message: 'Esta reserva ya no está pendiente de pago.',
            ),
    ];
  }
}

/// What has to be paid and until when: the amount, large, and the deadline
/// under it when the API gave one.
class _AmountDue extends StatelessWidget {
  const _AmountDue({required this.amount, required this.expiresAt});

  final double amount;
  final DateTime? expiresAt;

  @override
  Widget build(BuildContext context) {
    final expiresAt = this.expiresAt;

    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total a pagar',
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          Text(
            formatCop(amount),
            key: const Key('payment_amount'),
            style: AppTextStyles.h2,
          ),
          if (expiresAt != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            // No full stop: the time already ends with the one of "p. m.".
            Text(
              'Puedes pagar hasta el ${_deadlineLabel(expiresAt)}',
              key: const Key('payment_deadline'),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Says that the payment page did not open. The button that opens it stays
/// next to this, to try again.
class _OpenFailedNotice extends StatelessWidget {
  const _OpenFailedNotice();

  @override
  Widget build(BuildContext context) {
    return const AppNotice(
      key: Key('payment_open_failed'),
      type: AppNoticeType.error,
      message: 'No pudimos abrir la página de pago. Inténtalo de nuevo.',
    );
  }
}
