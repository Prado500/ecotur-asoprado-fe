import 'package:flutter/material.dart';
import '../../models/reservation_model.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text_style.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/date_formatter.dart';
import '../../utils/labels.dart';
import '../../view_models/payment_viewmodel.dart';
import '../common/app_card.dart';
import 'payment_panel.dart';

/// One reservation of the tourist's own list: its state, the package, the
/// day, how many people it is for and what it costs.
///
/// A reservation that waits for its payment also carries the payment panel,
/// which says until when it can be paid and takes the tourist to pay it. In
/// a wide card the panel goes beside the reservation; in a narrow one, under
/// it.
class ReservationCard extends StatelessWidget {
  /// Creates the card of [reservation]. With [payment], the state of its
  /// payment, the card offers to pay it.
  const ReservationCard({super.key, required this.reservation, this.payment});

  /// The reservation, as the list gave it.
  final Reservation reservation;

  /// The state of the payment of the reservation, or `null` when it is not
  /// waiting for one.
  final PaymentViewModel? payment;

  /// Width from which the payment panel goes beside the reservation.
  static const double _sideBySideMinWidth = 720;

  /// Width of the payment panel when it goes beside the reservation.
  static const double _paymentColumnWidth = 360;

  @override
  Widget build(BuildContext context) {
    final payment = this.payment;
    if (payment == null) return _buildCard(reservation, null);

    // Once the payment is asked about, the payment holds the newest state
    // of the reservation: the card follows it.
    return ListenableBuilder(
      listenable: payment,
      builder: (context, _) => _buildCard(payment.reservation, payment),
    );
  }

  Widget _buildCard(Reservation reservation, PaymentViewModel? payment) {
    final details = _Details(reservation: reservation);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: payment == null
          ? details
          : LayoutBuilder(
              builder: (context, constraints) {
                final panel = PaymentPanel(viewModel: payment);

                if (constraints.maxWidth >= _sideBySideMinWidth) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: details),
                      const SizedBox(width: AppSpacing.section),
                      SizedBox(width: _paymentColumnWidth, child: panel),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    details,
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Divider(),
                    ),
                    panel,
                  ],
                );
              },
            ),
    );
  }
}

/// What the reservation is: its state first, then the package and the three
/// values the API gives of it.
class _Details extends StatelessWidget {
  const _Details({required this.reservation});

  final Reservation reservation;

  /// What the card is called when the API sent no name of the package.
  static const String _unnamedPackage = 'Reserva';

  @override
  Widget build(BuildContext context) {
    final people = partySizeLabel(reservation.partySize);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusBadge(status: reservation.status),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(
            reservation.serviceName ?? _unnamedPackage,
            style: AppTextStyles.h3,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _DetailRow(
          caption: 'Fecha',
          value: formatLongDate(reservation.reservationDate),
        ),
        if (people != null) _DetailRow(caption: 'Grupo', value: people),
        _DetailRow(caption: 'Total', value: formatCop(reservation.totalAmount)),
      ],
    );
  }
}

/// The state of a reservation, in words and with an icon of its own: the
/// colour is never the only signal. A state the client does not know is
/// shown as it arrives.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  /// The state, as the API names it.
  final String status;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = switch (status) {
      'pending' => (Icons.schedule_outlined, AppColors.info),
      'confirmed' => (Icons.check_circle_outlined, AppColors.positive),
      'cancelled' => (Icons.cancel_outlined, AppColors.inkMuted),
      'expired' => (Icons.timer_off_outlined, AppColors.inkMuted),
      _ => (Icons.info_outlined, AppColors.inkMuted),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.iconSmall, color: color),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            reservationStatusLabel(status),
            style: AppTextStyles.labelStrong.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// One value of the reservation: what it is, and the value after it. A
/// screen reader says both at once.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.caption, required this.value});

  final String caption;
  final String value;

  /// Width kept for the caption, so the values of a card start in line.
  static const double _captionWidth = 64;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _captionWidth,
              child: Text(
                caption,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(value, style: AppTextStyles.bodyStrong)),
          ],
        ),
      ),
    );
  }
}
