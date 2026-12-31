import 'package:flutter/material.dart';
import '../../models/reservation_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/labels.dart';
import '../../view_models/reservation_detail_viewmodel.dart';
import '../common/app_button.dart';
import '../common/app_footer.dart';
import '../common/app_link.dart';
import '../common/app_notice.dart';
import '../common/app_shell.dart';

/// What the page of a reservation says of cancelling it: the button and its
/// question, that it is too late for one that is for today, why it could not
/// be cancelled and, once it is, what is owed for it (ADR-0013).
///
/// It paints the state of [ReservationDetailViewModel] and needs its
/// reservation to be there. With nothing to say it takes no room, so the
/// space over it is its own.
class CancelSection extends StatelessWidget {
  /// Creates the section over [viewModel]. With [expand] the button takes the
  /// whole width; without it, the one of its words, at the left.
  const CancelSection({
    super.key,
    required this.viewModel,
    required this.expand,
  });

  /// The state of the page of the reservation.
  final ReservationDetailViewModel viewModel;

  /// Whether the button takes the whole width.
  final bool expand;

  /// What the button that cancels says, on the page and in its question.
  static const String _cancelLabel = 'Cancelar reserva';

  /// Asks whether to cancel, saying what is given back, and with a yes
  /// cancels it.
  ///
  /// What the person reads and what is sent are the same one, taken before
  /// asking: a newer answer of the API changes neither.
  Future<void> _askToCancel(BuildContext context) async {
    final reservation = viewModel.reservation;
    final refund = reservation?.refundIfCancelled;
    if (reservation == null || refund == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('cancel_question'),
        // With large system text on a small phone the dialog scrolls and
        // its buttons stay in view.
        scrollable: true,
        title: const Text('¿Cancelar esta reserva?'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
          child: _Consequences(reservation: reservation, refund: refund),
        ),
        actions: [
          AppButton.text(
            key: const Key('cancel_keep'),
            label: 'Conservarla',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppButton.secondary(
            key: const Key('cancel_confirm'),
            label: _cancelLabel,
            isDanger: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) await viewModel.cancel(refund);
  }

  @override
  Widget build(BuildContext context) {
    final errorMessage = viewModel.cancelErrorMessage;
    final outcome = _buildOutcome();
    final children = [
      if (outcome != null)
        Semantics(liveRegion: viewModel.wasJustCancelled, child: outcome),
      if (errorMessage != null)
        Semantics(
          liveRegion: true,
          child: AppNotice(
            key: const Key('cancel_error'),
            type: AppNoticeType.error,
            message: errorMessage,
          ),
        ),
      if (viewModel.canCancel)
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton.secondary(
            key: const Key('reservation_cancel'),
            label: _cancelLabel,
            isDanger: true,
            expand: expand,
            isLoading: viewModel.isCancelling,
            onPressed: () => _askToCancel(context),
          ),
        ),
      if (viewModel.isTooLateToCancel) const _TooLate(),
    ];
    if (children.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: children,
      ),
    );
  }

  /// What became of a cancelled reservation: what is owed for it, that it was
  /// given back or, when nothing is owed and it has just been cancelled here,
  /// that it was. `null` when there is nothing to say.
  Widget? _buildOutcome() {
    final refundAmount = viewModel.reservation?.refundAmount ?? 0;
    final refundedAt = viewModel.reservation?.refundedAt;

    if (refundAmount > 0) {
      return refundedAt == null
          ? AppNotice(
              key: const Key('refund_pending'),
              title: 'Devolución pendiente',
              message:
                  'ASOPRADO te devolverá ${formatCop(refundAmount)} por fuera '
                  'de esta aplicación. Cuando quede hecha, lo verás aquí.',
            )
          : AppNotice(
              key: const Key('refund_done'),
              type: AppNoticeType.success,
              title: 'Devolución hecha',
              // No full stop: the time already ends with the one of "p. m.".
              message:
                  'ASOPRADO registró la devolución de '
                  '${formatCop(refundAmount)} el ${momentLabel(refundedAt)}',
            );
    }
    if (!viewModel.wasJustCancelled) return null;
    return const AppNotice(
      key: Key('reservation_cancelled'),
      type: AppNoticeType.success,
      title: 'Tu reserva quedó cancelada',
      message: 'La fecha quedó libre. Ya puedes hacer otra reserva.',
    );
  }
}

/// What cancelling the reservation means, inside the question: for a paid
/// one, what is given back, also when it is nothing; for an unpaid one, that
/// there is nothing to give back.
class _Consequences extends StatelessWidget {
  const _Consequences({required this.reservation, required this.refund});

  final Reservation reservation;

  /// What is given back, as the API wrote it.
  final String refund;

  /// The state of a reservation that is paid.
  static const String _confirmedStatus = 'confirmed';

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(refund) ?? 0;
    if (amount <= 0 && reservation.status != _confirmedStatus) {
      return const Text(
        'La fecha quedará libre. No hay ningún pago aprobado, así que no hay '
        'dinero que devolver. Si acabas de pagar, espera a que tu pago se '
        'confirme.',
      );
    }

    final paid = formatCop(reservation.totalAmount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Se te devolverá',
                style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
              ),
              Text(
                formatCop(amount),
                key: const Key('cancel_refund'),
                style: AppTextStyles.h2,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          amount > 0
              ? 'De los $paid que pagaste. La devolución la hace ASOPRADO por '
                    'fuera de esta aplicación. La fecha quedará libre y no '
                    'podrás deshacerlo.'
              : 'Pagaste $paid y ya pasó el plazo para recibir una '
                    'devolución. La fecha quedará libre y no podrás '
                    'deshacerlo.',
        ),
      ],
    );
  }
}

/// Until when a reservation could be cancelled, for one that is for today,
/// and who to write to. The address is a link that asks the frame around the
/// page to open the mail program, as the foot does.
class _TooLate extends StatelessWidget {
  const _TooLate();

  @override
  Widget build(BuildContext context) {
    final openEmail = AppShell.emailOpenerOf(context);

    // The address goes on to the next line where both do not fit in one.
    return Wrap(
      key: const Key('cancel_too_late'),
      spacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Una reserva se puede cancelar hasta el día anterior. Si necesitas '
          'ayuda, escríbenos a',
          style: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        ),
        AppLink(
          key: const Key('cancel_contact'),
          label: AppFooter.contactEmail,
          onTap: () => openEmail(AppFooter.contactEmail),
        ),
      ],
    );
  }
}
