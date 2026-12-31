import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/labels.dart';
import '../../view_models/payment_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_notice.dart';

/// Pays one reservation with one tap, which opens the payment page, and
/// says what the API knows of that payment (ADR-0010, ADR-0011).
///
/// It paints the stage of its [PaymentViewModel]. What the reservation costs
/// is not repeated here: whatever surrounds the panel says it. The button
/// that was tapped stays where it is, without taking another tap, until the
/// payment page is open or something failed. What became of the reservation
/// is read from the API, when the person comes back to the application and
/// with a button, and it is never taken as paid for coming back.
class PaymentPanel extends StatefulWidget {
  /// Creates the panel of the payment [viewModel] holds.
  const PaymentPanel({super.key, required this.viewModel, this.onPay});

  /// The state of the payment of one reservation.
  final PaymentViewModel viewModel;

  /// Pays the reservation in place of [PaymentViewModel.pay], for a page
  /// that has something of its own to do with the same tap.
  final VoidCallback? onPay;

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
          PaymentStage.opened => _buildOpened(),
          PaymentStage.notOpened => _buildFailed(
            const AppNotice(
              key: Key('payment_open_failed'),
              type: AppNoticeType.error,
              message:
                  'No pudimos abrir la página de pago. Inténtalo de nuevo.',
            ),
          ),
          PaymentStage.failed => _buildFailed(
            AppNotice(
              key: const Key('payment_failed'),
              type: AppNoticeType.error,
              title: 'No pudimos preparar el pago',
              message: widget.viewModel.errorMessage ?? '',
            ),
          ),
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
          PaymentStage.notApproved => _buildNotApproved(),
          PaymentStage.attemptNotApproved => _buildAttemptNotApproved(),
          PaymentStage.settled => _buildSettled(),
        },
      ),
    );
  }

  /// Pays the reservation, in the way of the page when it has one.
  void _pay() {
    final onPay = widget.onPay;
    onPay == null ? widget.viewModel.pay() : onPay();
  }

  /// Until when the reservation can be paid, when the API has said it.
  List<Widget> _buildDeadline() {
    final expiresAt = widget.viewModel.expiresAt;
    return [if (expiresAt != null) _Deadline(expiresAt: expiresAt)];
  }

  /// The main button of a reservation that can be paid.
  Widget _buildPayButton() {
    return AppButton.primary(
      key: const Key('payment_request'),
      label: 'Pagar',
      expand: true,
      isLoading: widget.viewModel.isPaying,
      onPressed: _pay,
    );
  }

  /// The way to the payment page when it is not the main thing to do.
  Widget _buildReopenButton(String label) {
    return AppButton.secondary(
      key: const Key('payment_reopen'),
      label: label,
      icon: Icons.credit_card_outlined,
      expand: true,
      isLoading: widget.viewModel.isPaying,
      onPressed: _pay,
    );
  }

  /// Nothing asked for yet: until when the reservation can be paid and the
  /// button that pays it.
  List<Widget> _buildIdle() => [..._buildDeadline(), _buildPayButton()];

  /// The payment page was opened. On the web it is about to take the place
  /// of this one, and nobody can tell whether it will: the button stays in
  /// view. On Android it is in the browser, over the application.
  List<Widget> _buildOpened() {
    return [
      const AppNotice(
        key: Key('payment_opened'),
        message: kIsWeb
            ? 'Te estamos llevando a la página de pago.'
            : 'Abrimos la página de pago en tu navegador. Cuando termines, '
                  'vuelve a la aplicación.',
      ),
      _buildReopenButton('Ir a la página de pago'),
    ];
  }

  /// Paying did not get to the payment page, for the reason the [notice]
  /// gives. The reservation is still there, with until when it can be paid,
  /// and only its payment is asked for again.
  List<Widget> _buildFailed(AppNotice notice) {
    return [
      notice,
      ..._buildDeadline(),
      AppButton.primary(
        key: const Key('payment_retry'),
        label: 'Reintentar',
        icon: Icons.refresh_outlined,
        expand: true,
        isLoading: widget.viewModel.isPaying,
        onPressed: _pay,
      ),
    ];
  }

  /// The API gives the payment the person came back from as not approved:
  /// the reservation is still pending and can be paid again.
  List<Widget> _buildNotApproved() {
    return [
      const AppNotice(
        key: Key('payment_not_approved'),
        type: AppNoticeType.error,
        title: 'Este pago no fue aprobado',
        message: 'Tu reserva sigue pendiente. Puedes intentarlo de nuevo.',
      ),
      ..._buildDeadline(),
      _buildPayButton(),
    ];
  }

  /// The API lists an attempt that was not approved, and the person may have
  /// paid again after it: the way to pay and, second, the way to ask again.
  List<Widget> _buildAttemptNotApproved() {
    final viewModel = widget.viewModel;

    return [
      const AppNotice(
        key: Key('payment_attempt_not_approved'),
        type: AppNoticeType.error,
        title: 'Un intento de pago no fue aprobado',
        message:
            'Puedes intentarlo de nuevo. Si ya pagaste otra vez, actualiza '
            'en un momento.',
      ),
      ..._buildRefreshError(),
      ..._buildDeadline(),
      _buildPayButton(),
      AppButton.secondary(
        key: const Key('payment_refresh'),
        label: 'Actualizar estado',
        icon: Icons.refresh_outlined,
        expand: true,
        isLoading: viewModel.isRefreshing,
        onPressed: viewModel.isPaying ? null : viewModel.refresh,
      ),
    ];
  }

  /// Why asking what became of the reservation did not work, when it did
  /// not.
  List<Widget> _buildRefreshError() {
    final refreshError = widget.viewModel.refreshErrorMessage;
    return [
      if (refreshError != null)
        AppNotice(
          key: const Key('payment_refresh_failed'),
          type: AppNoticeType.error,
          message: refreshError,
        ),
    ];
  }

  /// The person is back and the API has said nothing of the payment yet: a
  /// way to ask again and the way back to the payment page. Only a
  /// transaction tells that there is a payment to confirm.
  List<Widget> _buildConfirming() {
    final viewModel = widget.viewModel;

    return [
      viewModel.isBackWithTransaction
          ? const AppNotice(
              key: Key('payment_confirming'),
              title: 'Estamos confirmando tu pago',
              message:
                  'Si ya pagaste, actualiza en un momento para ver el estado '
                  'de tu reserva.',
            )
          : const AppNotice(
              key: Key('payment_confirming'),
              title: 'Tu reserva sigue pendiente de pago',
              message:
                  'Si ya pagaste, actualiza en un momento. Si no, vuelve a la '
                  'página de pago.',
            ),
      ..._buildRefreshError(),
      AppButton.primary(
        key: const Key('payment_refresh'),
        label: 'Actualizar estado',
        icon: Icons.refresh_outlined,
        expand: true,
        isLoading: viewModel.isRefreshing,
        onPressed: viewModel.isPaying ? null : viewModel.refresh,
      ),
      _buildReopenButton('Volver a la página de pago'),
    ];
  }

  /// The API said the reservation is no longer pending: that it is
  /// confirmed or, in any other state, only that there is nothing to pay.
  List<Widget> _buildSettled() {
    return [
      widget.viewModel.isConfirmed
          ? const AppNotice(
              key: Key('payment_confirmed'),
              type: AppNoticeType.success,
              title: 'Tu reserva está confirmada',
              message: 'Ya no tienes nada pendiente por pagar en esta reserva.',
            )
          : const AppNotice(
              key: Key('payment_closed'),
              message: 'Esta reserva ya no está pendiente de pago.',
            ),
    ];
  }
}

/// Until when the reservation can be paid. The API gives the moment in UTC
/// and it is read in local time.
class _Deadline extends StatelessWidget {
  const _Deadline({required this.expiresAt});

  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) {
    // No full stop: the time already ends with the one of "p. m.".
    return Text(
      'Puedes pagar hasta el ${momentLabel(expiresAt)}',
      key: const Key('payment_deadline'),
      style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
    );
  }
}
