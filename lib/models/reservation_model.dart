import '../utils/date_formatter.dart';

/// A reservation: one package on one day, for the people the package fixes.
///
/// The API sends it in four shapes, and this class reads the four. The
/// answer to creating one carries the tourist's [cedula]; a row of the
/// tourist's own list carries [serviceName] and [createdAt] instead; one of
/// the tourist's own asked for by its id is that same row plus its
/// [payments], its [unapprovedPayments] and what cancelling it means
/// ([canCancel], [refundIfCancelled], [refundAmount] and [refundedAt]); a
/// row of the administrator's list carries all of the first two and
/// [touristDeletedAt]. What a shape does not bring stays `null`, the two
/// lists of payments, empty, and [canCancel], `false`.
class Reservation {
  /// Creates a reservation from values already read.
  const Reservation({
    required this.id,
    required this.serviceId,
    required this.reservationDate,
    required this.status,
    required this.totalAmount,
    required this.partySize,
    this.expiresAt,
    this.serviceName,
    this.createdAt,
    this.cedula,
    this.touristDeletedAt,
    this.payments = const [],
    this.unapprovedPayments = const [],
    this.canCancel = false,
    this.refundIfCancelled,
    this.refundAmount,
    this.refundedAt,
  });

  /// Reads a reservation in any of the four shapes of the API.
  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] ?? 0,
      serviceId: json['service_id'] ?? 0,
      reservationDate: DateTime.parse(json['reservation_date'].toString()),
      status: json['status'] ?? '',
      totalAmount: _readAmount(json['total_amount']),
      partySize: json['party_size_snapshot'] ?? 0,
      expiresAt: _readUtc(json['expires_at']),
      serviceName: json['service_name'],
      createdAt: _readUtc(json['created_at']),
      cedula: json['cedula'],
      touristDeletedAt: _readUtc(json['tourist_deleted_at']),
      payments: [
        for (final payment in json['payments'] as List? ?? const [])
          ReservationPayment.fromJson(payment as Map<String, dynamic>),
      ],
      unapprovedPayments: [
        for (final payment in json['unapproved_payments'] as List? ?? const [])
          UnapprovedPayment.fromJson(payment as Map<String, dynamic>),
      ],
      canCancel: json['can_cancel'] ?? false,
      refundIfCancelled: json['refund_if_cancelled']?.toString(),
      refundAmount: json['refund_amount'] == null
          ? null
          : _readAmount(json['refund_amount']),
      refundedAt: _readUtc(json['refunded_at']),
    );
  }

  /// Identifier of the reservation; paying it asks for it.
  final int id;

  /// Identifier of the package that was booked.
  final int serviceId;

  /// The day of the service: a calendar day, not a moment.
  final DateTime reservationDate;

  /// State as the API names it (`pending`, `confirmed`, `cancelled` or
  /// `expired`); `reservationStatusLabel` turns it into words.
  final String status;

  /// What the reservation costs, in pesos.
  final double totalAmount;

  /// How many people the package was for when it was booked
  /// (`party_size_snapshot`): a later change to the package does not move it.
  final int partySize;

  /// Until when it can be paid, in UTC. `null` when the API sends none.
  final DateTime? expiresAt;

  /// Name of the package. The answer to creating a reservation has none.
  final String? serviceName;

  /// When it was created, in UTC. The answer to creating a reservation has
  /// none.
  final DateTime? createdAt;

  /// Cédula of the tourist who booked. The tourist's own list has none.
  final String? cedula;

  /// When the tourist's account went to the bin, in UTC; `null` when it is
  /// not there. Only the administrator's list sends it.
  final DateTime? touristDeletedAt;

  /// The approved payments the API has for the reservation. Only the answer
  /// for one reservation brings them, and it may bring none, also for a
  /// confirmed one: an empty list does not say that it was not paid.
  final List<ReservationPayment> payments;

  /// The payments of the reservation that ended without being approved.
  /// Only the answer for one reservation brings them. A payment without an
  /// outcome is neither here nor in [payments].
  final List<UnapprovedPayment> unapprovedPayments;

  /// Whether the API lets its tourist cancel it now. A shape that does not
  /// say it cannot be cancelled from.
  final bool canCancel;

  /// What cancelling it now gives back, in pesos and also when it is zero,
  /// or `null` when it cannot be cancelled. It is the text of the API,
  /// untouched: cancelling sends it back, and the API compares it with its
  /// own (ADR-0013).
  final String? refundIfCancelled;

  /// What its tourist is owed for having cancelled it, in pesos, or `null`
  /// when nothing. It is not [ReservationPayment.refundDue], which is about
  /// a payment.
  final double? refundAmount;

  /// When [refundAmount] was given back, in UTC, or `null` while it was not.
  final DateTime? refundedAt;
}

/// A payment of a reservation that the payment gateway approved.
class ReservationPayment {
  /// Creates a payment from values already read.
  const ReservationPayment({
    required this.reference,
    required this.refundDue,
    this.gatewayTransactionId,
    this.settledAt,
  });

  /// Reads one of the `payments` of `GET /reservas/mias/{id}`.
  factory ReservationPayment.fromJson(Map<String, dynamic> json) {
    return ReservationPayment(
      reference: json['reference'] ?? '',
      gatewayTransactionId: json['gateway_transaction_id'],
      settledAt: _readUtc(json['settled_at']),
      refundDue: json['refund_due'] ?? false,
    );
  }

  /// Reference of the payment attempt.
  final String reference;

  /// Identifier the gateway gave the transaction, or `null` when the API has
  /// none.
  final String? gatewayTransactionId;

  /// When the payment was settled, in UTC, or `null` when the API does not
  /// say.
  final DateTime? settledAt;

  /// Whether the money arrived and has to be given back: `false` for the
  /// payment that confirmed the reservation.
  final bool refundDue;
}

/// A payment of a reservation that the payment gateway did not approve.
class UnapprovedPayment {
  /// Creates a payment from values already read.
  const UnapprovedPayment({required this.status, this.gatewayTransactionId});

  /// Reads one of the `unapproved_payments` of `GET /reservas/mias/{id}`.
  factory UnapprovedPayment.fromJson(Map<String, dynamic> json) {
    return UnapprovedPayment(
      gatewayTransactionId: json['gateway_transaction_id'],
      status: json['status'] ?? '',
    );
  }

  /// Identifier the gateway gave the transaction, or `null` when the API has
  /// none.
  final String? gatewayTransactionId;

  /// How it ended, as the API names it: `declined`, `voided` or `error`.
  final String status;
}

/// How many reservations are in each state, as `GET /reservas/por-estado`
/// counts them.
class ReservationStatusCounts {
  /// Creates the four counts.
  const ReservationStatusCounts({
    required this.pending,
    required this.confirmed,
    required this.cancelled,
    required this.expired,
  });

  /// Reads the four integers of the API; a missing one counts as zero.
  factory ReservationStatusCounts.fromJson(Map<String, dynamic> json) {
    return ReservationStatusCounts(
      pending: json['pending'] ?? 0,
      confirmed: json['confirmed'] ?? 0,
      cancelled: json['cancelled'] ?? 0,
      expired: json['expired'] ?? 0,
    );
  }

  /// Reservations waiting for their payment.
  final int pending;

  /// Reservations already paid.
  final int confirmed;

  /// Reservations that were cancelled.
  final int cancelled;

  /// Reservations whose time to pay ran out.
  final int expired;
}

/// What the API answers when a payment is asked for: where to pay, how much
/// and until when.
class PaymentCheckout {
  /// Creates a checkout from values already read.
  const PaymentCheckout({
    required this.reference,
    required this.status,
    required this.amount,
    required this.checkoutUrl,
    this.expiresAt,
  });

  /// Reads the answer of `POST /reservas/{id}/pagos`, which is the same body
  /// for a new attempt (201) and for one that already existed (200).
  factory PaymentCheckout.fromJson(Map<String, dynamic> json) {
    return PaymentCheckout(
      reference: json['reference'] ?? '',
      status: json['status'] ?? '',
      amount: _readAmount(json['amount']),
      checkoutUrl: json['checkout_url'] ?? '',
      expiresAt: _readUtc(json['expires_at']),
    );
  }

  /// Reference of the payment attempt.
  final String reference;

  /// State of the attempt as the API names it. The client keeps it and does
  /// not decide anything with it: whether a reservation is paid is read from
  /// the reservation.
  final String status;

  /// What has to be paid, in pesos.
  final double amount;

  /// Address of the payment page, exactly as the API sent it: it is opened,
  /// never read or changed.
  final String checkoutUrl;

  /// Until when the attempt can be paid, in UTC. `null` when the API sends
  /// none.
  final DateTime? expiresAt;
}

/// The filters of the administrator's list of reservations.
///
/// Every one is optional. The API rejects a filter that arrives empty, so a
/// filter that is not set, or is blank, is left out of the query instead of
/// being sent without a value.
class ReservationFilters {
  /// Creates a set of filters; without arguments, none.
  const ReservationFilters({
    this.cedula,
    this.serviceId,
    this.status,
    this.dateFrom,
    this.dateTo,
    this.createdFrom,
    this.createdTo,
  });

  /// Cédula of the tourist who booked.
  final String? cedula;

  /// Identifier of the package.
  final int? serviceId;

  /// One of the four states, or `live`: confirmed, or pending and still
  /// within its time to pay.
  final String? status;

  /// Start of the range of service days (`date_from`).
  final DateTime? dateFrom;

  /// End of the range of service days (`date_to`).
  final DateTime? dateTo;

  /// Start of the range of creation days (`created_from`).
  final DateTime? createdFrom;

  /// End of the range of creation days (`created_to`).
  final DateTime? createdTo;

  /// The query the API takes: only the filters that are set, with the names
  /// of the API and the days as `AAAA-MM-DD`.
  Map<String, String> toQueryParameters() => {
    'cedula': ?_filled(cedula),
    'service_id': ?serviceId?.toString(),
    'status': ?_filled(status),
    'date_from': ?_day(dateFrom),
    'date_to': ?_day(dateTo),
    'created_from': ?_day(createdFrom),
    'created_to': ?_day(createdTo),
  };

  static String? _filled(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static String? _day(DateTime? date) =>
      date == null ? null : formatApiDate(date);
}

/// An amount of the API as a number, whether it arrives as a number or as
/// text ("85000.00"); one that cannot be read counts as zero.
double _readAmount(Object? value) => double.tryParse(value.toString()) ?? 0.0;

/// A moment of the API, kept in UTC, or `null` when there is none.
///
/// The API speaks in UTC. Text without an offset would be read by
/// [DateTime.parse] as local time, hours away from what the API meant, so its
/// fields are taken as UTC.
DateTime? _readUtc(Object? value) {
  if (value == null) return null;
  final parsed = DateTime.tryParse(value.toString());
  if (parsed == null || parsed.isUtc) return parsed;
  return DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
    parsed.hour,
    parsed.minute,
    parsed.second,
    parsed.millisecond,
    parsed.microsecond,
  );
}
