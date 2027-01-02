import 'package:flutter/material.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/labels.dart';
import '../../view_models/admin_reservation_detail_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_card.dart';
import '../common/app_notice.dart';
import '../common/app_text_field.dart';

/// What the page of a reservation says of its refund: how much is owed, with
/// the field and the button that record it as done; or that it is done, when
/// and with which receipt (ADR-0015).
///
/// Recording it cannot be undone, so the button asks first, with the amount,
/// the tourist and the receipt in view. A "no" and a failure keep what was
/// typed.
class RefundSection extends StatefulWidget {
  /// Creates the section over [viewModel], whose reservation has to be here.
  /// Whoever builds this listens to it.
  const RefundSection({super.key, required this.viewModel});

  /// The state of the page of the reservation.
  final AdminReservationDetailViewModel viewModel;

  @override
  State<RefundSection> createState() => _RefundSectionState();
}

class _RefundSectionState extends State<RefundSection> {
  /// What the button that records the refund says, on the page and in its
  /// question.
  static const String _recordLabel = 'Registrar devolución';

  final TextEditingController _receiptController = TextEditingController();

  @override
  void dispose() {
    _receiptController.dispose();
    super.dispose();
  }

  /// Asks whether to record the refund and, with a yes, records it with the
  /// receipt the question showed.
  Future<void> _askToRecord() async {
    final viewModel = widget.viewModel;
    final receipt = _receiptController.text.trim();
    if (viewModel.isRecording || !viewModel.checkReceipt(receipt)) return;

    final amount = formatCop(viewModel.refundAmount);
    final tourist = viewModel.reservation?.touristName ?? '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('refund_question'),
        // With large system text on a small phone the dialog scrolls and
        // its buttons stay in view.
        scrollable: true,
        title: const Text('¿Registrar esta devolución?'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
          child: Text(
            '$amount para $tourist, con el comprobante "$receipt". No podrás '
            'deshacerlo ni corregirlo.',
            key: const Key('refund_question_data'),
          ),
        ),
        actions: [
          AppButton.text(
            key: const Key('refund_back'),
            label: 'Volver',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton.primary(
            key: const Key('refund_confirm'),
            label: _recordLabel,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) await viewModel.recordRefund(receipt);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final errorMessage = viewModel.refundErrorMessage;
    final error = errorMessage == null
        ? null
        : Semantics(
            liveRegion: true,
            child: AppNotice(
              key: const Key('refund_error'),
              type: AppNoticeType.error,
              message: errorMessage,
            ),
          );

    if (viewModel.isRefundPending) return _buildPending(error);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.md,
      children: [?error, if (viewModel.isRefundDone) _buildDone()],
    );
  }

  Widget _buildPending(Widget? error) {
    final viewModel = widget.viewModel;

    return AppCard(
      key: const Key('refund_pending'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Semantics(
            header: true,
            child: const Text('Devolución pendiente', style: AppTextStyles.h3),
          ),
          Text(
            'Se le deben ${formatCop(viewModel.refundAmount)} al turista. '
            'Regístrala cuando ASOPRADO ya le haya enviado el dinero.',
          ),
          AppTextField(
            key: const Key('refund_receipt'),
            label: 'Comprobante',
            helper: 'Por ejemplo, Nequi M-48213',
            controller: _receiptController,
            errorText: viewModel.receiptError,
            textInputAction: TextInputAction.done,
            onChanged: (_) => viewModel.clearReceiptError(),
            onSubmitted: (_) => _askToRecord(),
          ),
          ?error,
          AppButton.primary(
            key: const Key('refund_record'),
            label: _recordLabel,
            expand: true,
            isLoading: viewModel.isRecording,
            onPressed: _askToRecord,
          ),
        ],
      ),
    );
  }

  Widget _buildDone() {
    final receipt = widget.viewModel.refundReceipt;
    final refundedAt = widget.viewModel.refundedAt;

    return Semantics(
      liveRegion: true,
      child: AppNotice(
        key: const Key('refund_done'),
        type: AppNoticeType.success,
        title: 'Devolución hecha',
        // No full stop: the time already ends with the one of "p. m.".
        message: [
          if (receipt != null) 'Comprobante: $receipt',
          if (refundedAt != null) 'Registrada el ${momentLabel(refundedAt)}',
        ].join('\n'),
      ),
    );
  }
}
