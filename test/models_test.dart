import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/models/tourist_service_model.dart';
import 'package:flutter_test/flutter_test.dart';

// Nothing is doubled here: a model only reads the JSON it is given. Each map
// has the fields the contract of the API lists for that answer.

/// A package as `GET /servicios/` sends it, with [changes] on top.
Map<String, dynamic> packageJson([Map<String, dynamic> changes = const {}]) => {
  'id': 83,
  'name': 'Ruta del arroz',
  'description': 'Un día entre arrozales.',
  'category': 'agroturismo',
  'base_price': '85000.00',
  'party_size': 6,
  'is_available': true,
  'availability_mode': 'date_ranges',
  'availability_windows': [
    {'start_date': '2027-01-10', 'end_date': '2027-01-20'},
    {'start_date': '2027-03-01', 'end_date': '2027-03-05'},
  ],
  'min_lead_days': 3,
  'images': [
    {'id': 1, 'image_url': 'https://cdn.example/a.jpg', 'is_primary': true},
    {'id': 2, 'image_url': 'https://cdn.example/b.jpg', 'is_primary': false},
  ],
  ...changes,
};

/// The answer to `POST /reservas/` (201).
Map<String, dynamic> createdReservationJson() => {
  'id': 41,
  'service_id': 83,
  'cedula': '1094123456',
  'reservation_date': '2027-01-15',
  'status': 'pending',
  'total_amount': '85000.00',
  'party_size_snapshot': 6,
  'expires_at': '2026-12-26T17:30:00Z',
};

/// A row of `GET /reservas/mias`.
Map<String, dynamic> ownReservationJson() => {
  'id': 41,
  'service_id': 83,
  'service_name': 'Ruta del arroz',
  'reservation_date': '2027-01-15',
  'status': 'confirmed',
  'total_amount': '85000.00',
  'party_size_snapshot': 6,
  'expires_at': '2026-12-26T17:30:00Z',
  'created_at': '2026-12-26T17:00:00Z',
};

/// A payment as `GET /reservas/mias/{id}` lists it, with [changes] on top.
Map<String, dynamic> paymentJson([Map<String, dynamic> changes = const {}]) => {
  'reference': 'R-41-1',
  'gateway_transaction_id': '1234-1610641025-49201',
  'settled_at': '2026-12-26T17:20:00Z',
  'refund_due': false,
  ...changes,
};

/// A payment that was not approved, as `GET /reservas/mias/{id}` lists it.
Map<String, dynamic> unapprovedPaymentJson(
  String? transactionId, {
  String status = 'declined',
}) => {'gateway_transaction_id': transactionId, 'status': status};

/// A row of `GET /reservas/`, with [changes] on top: the own row plus the
/// tourist and the refund, which is none unless [changes] say otherwise.
Map<String, dynamic> adminReservationJson({
  String? touristDeletedAt,
  Map<String, dynamic> changes = const {},
}) => {
  ...ownReservationJson(),
  'cedula': '1094123456',
  'first_name': 'Ana',
  'last_name': 'Ruiz',
  'email': 'ana@correo.com',
  'tourist_deleted_at': touristDeletedAt,
  'refund_amount': null,
  'refunded_at': null,
  'refund_receipt': null,
  ...changes,
};

/// A payment as `GET /reservas/{id}` lists it, with [changes] on top.
Map<String, dynamic> adminPaymentJson([
  Map<String, dynamic> changes = const {},
]) => {
  ...paymentJson(),
  'id': 5,
  'status': 'approved',
  'amount': '85000.00',
  'payment_method': 'NEQUI',
  'created_at': '2026-12-26T17:10:00Z',
  ...changes,
};

/// A change as the `audit_trail` of `GET /reservas/{id}` lists it.
Map<String, dynamic> auditJson(
  String entityName,
  String action,
  Map<String, dynamic>? changes, {
  String performedBy = 'system',
  String timestamp = '2026-12-26T17:20:00Z',
}) => {
  'id': 1,
  'entity_name': entityName,
  'entity_id': '41',
  'action': action,
  'changes': changes,
  'performed_by': performedBy,
  'timestamp': timestamp,
};

/// The answer of `GET /reservas/{id}`: a row of the list, with [changes] on
/// top, its [payments] and its [auditTrail].
Map<String, dynamic> adminDetailJson({
  Map<String, dynamic> changes = const {},
  List<Map<String, dynamic>> payments = const [],
  List<Map<String, dynamic>> auditTrail = const [],
}) => {
  ...adminReservationJson(changes: changes),
  'payments': payments,
  'audit_trail': auditTrail,
};

void main() {
  group('TouristService.fromJson', () {
    test('reads a package with the whole contract', () {
      final package = TouristService.fromJson(packageJson());

      expect(package.id, 83);
      expect(package.name, 'Ruta del arroz');
      expect(package.description, 'Un día entre arrozales.');
      expect(package.category, 'agroturismo');
      expect(package.basePrice, 85000);
      expect(package.partySize, 6);
      expect(package.isAvailable, isTrue);
      expect(package.availabilityMode, 'date_ranges');
      expect(package.minLeadDays, 3);
      expect(package.availabilityWindows, hasLength(2));
      expect(package.availabilityWindows[0].startDate, DateTime(2027, 1, 10));
      expect(package.availabilityWindows[0].endDate, DateTime(2027, 1, 20));
      expect(package.availabilityWindows[1].startDate, DateTime(2027, 3, 1));
      expect(package.availabilityWindows[1].endDate, DateTime(2027, 3, 5));
      expect(package.imageUrls, [
        'https://cdn.example/a.jpg',
        'https://cdn.example/b.jpg',
      ]);
    });

    test('reads a package that is always available, without windows', () {
      final package = TouristService.fromJson(
        packageJson({
          'availability_mode': 'always',
          'availability_windows': <dynamic>[],
        }),
      );

      expect(package.availabilityMode, 'always');
      expect(package.availabilityWindows, isEmpty);
      expect(package.partySize, 6);
    });

    test('gives a neutral value to each field the API leaves out', () {
      final package = TouristService.fromJson({
        'id': 83,
        'name': 'Ruta del arroz',
        'base_price': '85000.00',
      });

      expect(package.partySize, 0);
      expect(package.availabilityMode, isEmpty);
      expect(package.availabilityWindows, isEmpty);
      expect(package.minLeadDays, 1);
      expect(package.imageUrls, isEmpty);
      expect(package.isAvailable, isFalse);
      expect(package.basePrice, 85000);
    });
  });

  group('Reservation.fromJson', () {
    test('reads the answer to creating a reservation', () {
      final reservation = Reservation.fromJson(createdReservationJson());

      expect(reservation.id, 41);
      expect(reservation.serviceId, 83);
      expect(reservation.cedula, '1094123456');
      expect(reservation.reservationDate, DateTime(2027, 1, 15));
      expect(reservation.status, 'pending');
      expect(reservation.totalAmount, 85000);
      expect(reservation.partySize, 6);
      expect(reservation.expiresAt, DateTime.utc(2026, 12, 26, 17, 30));
      expect(reservation.serviceName, isNull);
      expect(reservation.createdAt, isNull);
      expect(reservation.touristDeletedAt, isNull);
    });

    test('reads a row of the own list, which has a name and no cédula', () {
      final reservation = Reservation.fromJson(ownReservationJson());

      expect(reservation.serviceName, 'Ruta del arroz');
      expect(reservation.createdAt, DateTime.utc(2026, 12, 26, 17));
      expect(reservation.status, 'confirmed');
      expect(reservation.reservationDate, DateTime(2027, 1, 15));
      expect(reservation.totalAmount, 85000);
      expect(reservation.cedula, isNull);
      expect(reservation.touristDeletedAt, isNull);
    });

    test('reads a row of the admin list whose tourist is not in the bin', () {
      final reservation = Reservation.fromJson(adminReservationJson());

      expect(reservation.cedula, '1094123456');
      expect(reservation.serviceName, 'Ruta del arroz');
      expect(reservation.touristDeletedAt, isNull);
    });

    test('reads a row of the admin list whose tourist is in the bin', () {
      final reservation = Reservation.fromJson(
        adminReservationJson(touristDeletedAt: '2026-12-20T08:15:00Z'),
      );

      expect(reservation.cedula, '1094123456');
      expect(reservation.touristDeletedAt, DateTime.utc(2026, 12, 20, 8, 15));
    });

    test('reads in a row of the admin list who the tourist is, and that '
        'nothing is owed', () {
      final reservation = Reservation.fromJson(adminReservationJson());

      expect(reservation.touristName, 'Ana Ruiz');
      expect(reservation.email, 'ana@correo.com');
      expect(reservation.refundReceipt, isNull);
      expect(reservation.hasPendingRefund, isFalse);
    });

    test('tells in a row of the admin list a refund that is pending from one '
        'that is done', () {
      final pending = Reservation.fromJson(
        adminReservationJson(changes: {'refund_amount': '68000.00'}),
      );
      final done = Reservation.fromJson(
        adminReservationJson(
          changes: {
            'refund_amount': '68000.00',
            'refunded_at': '2027-01-02T20:10:00Z',
            'refund_receipt': 'Nequi M-48213',
          },
        ),
      );

      expect(pending.refundAmount, 68000);
      expect(pending.hasPendingRefund, isTrue);
      expect(done.hasPendingRefund, isFalse);
      expect(done.refundedAt, DateTime.utc(2027, 1, 2, 20, 10));
      expect(done.refundReceipt, 'Nequi M-48213');
    });

    test('keeps a moment in UTC whether or not its text carries an offset', () {
      final withOffset = Reservation.fromJson({
        ...createdReservationJson(),
        'expires_at': '2026-12-26T17:30:00+00:00',
      });
      final withoutOffset = Reservation.fromJson({
        ...createdReservationJson(),
        'expires_at': '2026-12-26T17:30:00',
      });

      expect(withOffset.expiresAt, DateTime.utc(2026, 12, 26, 17, 30));
      expect(withoutOffset.expiresAt, DateTime.utc(2026, 12, 26, 17, 30));
      expect(withoutOffset.expiresAt!.isUtc, isTrue);
    });

    test('leaves the deadline empty when the API sends none', () {
      final reservation = Reservation.fromJson({
        ...createdReservationJson(),
        'expires_at': null,
      });

      expect(reservation.expiresAt, isNull);
    });
  });

  group('the payments of a reservation', () {
    test('are read with their four fields, in the order of the API', () {
      final reservation = Reservation.fromJson({
        ...ownReservationJson(),
        'payments': [
          paymentJson(),
          paymentJson({'reference': 'R-41-2', 'refund_due': true}),
        ],
      });

      final [confirming, toGiveBack] = reservation.payments;
      expect(confirming.reference, 'R-41-1');
      expect(confirming.gatewayTransactionId, '1234-1610641025-49201');
      expect(confirming.settledAt, DateTime.utc(2026, 12, 26, 17, 20));
      expect(confirming.refundDue, isFalse);
      expect(toGiveBack.reference, 'R-41-2');
      expect(toGiveBack.refundDue, isTrue);
    });

    test('leave empty the transaction and the date the API sends as '
        'null', () {
      final payment = ReservationPayment.fromJson(
        paymentJson({'gateway_transaction_id': null, 'settled_at': null}),
      );

      expect(payment.reference, 'R-41-1');
      expect(payment.gatewayTransactionId, isNull);
      expect(payment.settledAt, isNull);
    });

    test('are none when the API sends an empty list, and when the shape has '
        'no payments', () {
      final withoutAny = Reservation.fromJson({
        ...ownReservationJson(),
        'payments': <Object>[],
      });

      expect(withoutAny.payments, isEmpty);
      expect(Reservation.fromJson(ownReservationJson()).payments, isEmpty);
    });

    test('that were not approved are read apart, with how each one ended and '
        'without a transaction when the API has none', () {
      final reservation = Reservation.fromJson({
        ...ownReservationJson(),
        'payments': [paymentJson()],
        'unapproved_payments': [
          unapprovedPaymentJson('1234-1-1'),
          unapprovedPaymentJson(null, status: 'error'),
        ],
      });

      final [declined, failed] = reservation.unapprovedPayments;
      expect(declined.gatewayTransactionId, '1234-1-1');
      expect(declined.status, 'declined');
      expect(failed.gatewayTransactionId, isNull);
      expect(failed.status, 'error');
      expect(reservation.payments, hasLength(1));
    });

    test('that were not approved are none when the shape does not bring '
        'them', () {
      final listed = Reservation.fromJson(ownReservationJson());

      expect(listed.unapprovedPayments, isEmpty);
    });
  });

  group('what cancelling a reservation means', () {
    test('is read with its four keys, and what would be given back stays as '
        'the text of the API', () {
      final active = Reservation.fromJson({
        ...ownReservationJson(),
        'can_cancel': true,
        'refund_if_cancelled': '192000.00',
        'refund_amount': null,
        'refunded_at': null,
      });
      final cancelled = Reservation.fromJson({
        ...ownReservationJson(),
        'status': 'cancelled',
        'can_cancel': false,
        'refund_if_cancelled': null,
        'refund_amount': '192000.00',
        'refunded_at': '2027-01-05T15:30:00Z',
      });

      expect(active.canCancel, isTrue);
      expect(active.refundIfCancelled, '192000.00');
      expect(active.refundAmount, isNull);
      expect(active.refundedAt, isNull);
      expect(cancelled.canCancel, isFalse);
      expect(cancelled.refundIfCancelled, isNull);
      expect(cancelled.refundAmount, 192000);
      expect(cancelled.refundedAt, DateTime.utc(2027, 1, 5, 15, 30));
    });

    test('is that it cannot be cancelled when the shape does not say it', () {
      final listed = Reservation.fromJson(ownReservationJson());

      expect(listed.canCancel, isFalse);
      expect(listed.refundIfCancelled, isNull);
      expect(listed.refundAmount, isNull);
      expect(listed.refundedAt, isNull);
    });
  });

  group('AdminReservationDetail.fromJson', () {
    test('reads the reservation, every payment and the history, in the order '
        'of the API', () {
      final detail = AdminReservationDetail.fromJson(
        adminDetailJson(
          payments: [
            adminPaymentJson({'id': 4, 'status': 'declined'}),
            adminPaymentJson({'refund_due': true}),
          ],
          auditTrail: [
            auditJson('Reservation', 'CREATE', {'status': 'pending'}),
            auditJson('Reservation', 'UPDATE', {
              'status': {'old': 'pending', 'new': 'confirmed'},
            }),
          ],
        ),
      );

      expect(detail.reservation.cedula, '1094123456');
      // A declined payment never passes for one of the approved ones.
      expect(detail.reservation.payments, isEmpty);
      final [declined, toGiveBack] = detail.payments;
      expect(declined.id, 4);
      expect(declined.status, 'declined');
      expect(declined.refundDue, isFalse);
      expect(toGiveBack.amount, 85000);
      expect(toGiveBack.paymentMethod, 'NEQUI');
      expect(toGiveBack.gatewayTransactionId, '1234-1610641025-49201');
      expect(toGiveBack.settledAt, DateTime.utc(2026, 12, 26, 17, 20));
      expect(toGiveBack.createdAt, DateTime.utc(2026, 12, 26, 17, 10));
      expect(toGiveBack.refundDue, isTrue);
      expect(detail.auditTrail.map((entry) => entry.action), [
        'CREATE',
        'UPDATE',
      ]);
    });

    test('leaves empty what a payment without an outcome brings as null', () {
      final payment = AdminPayment.fromJson(
        adminPaymentJson({
          'status': 'pending',
          'payment_method': null,
          'gateway_transaction_id': null,
          'settled_at': null,
        }),
      );

      expect(payment.status, 'pending');
      expect(payment.paymentMethod, isNull);
      expect(payment.gatewayTransactionId, isNull);
      expect(payment.settledAt, isNull);
      expect(payment.createdAt, isNotNull);
    });
  });

  group('ReservationStatusCounts.fromJson', () {
    test('reads the four counts', () {
      final counts = ReservationStatusCounts.fromJson({
        'pending': 2,
        'confirmed': 7,
        'cancelled': 1,
        'expired': 4,
      });

      expect(counts.pending, 2);
      expect(counts.confirmed, 7);
      expect(counts.cancelled, 1);
      expect(counts.expired, 4);
    });

    test('counts a state the API leaves out as zero', () {
      final counts = ReservationStatusCounts.fromJson({'confirmed': 7});

      expect(counts.pending, 0);
      expect(counts.confirmed, 7);
      expect(counts.cancelled, 0);
      expect(counts.expired, 0);
    });
  });

  group('PaymentCheckout.fromJson', () {
    test('reads the checkout and leaves its address untouched', () {
      const address = 'https://checkout.example/p/?reference=R-41&note=a%20b';

      final checkout = PaymentCheckout.fromJson({
        'reference': 'R-41',
        'status': 'pending',
        'amount': '85000.00',
        'expires_at': '2026-12-26T17:30:00Z',
        'checkout_url': address,
      });

      expect(checkout.reference, 'R-41');
      expect(checkout.status, 'pending');
      expect(checkout.amount, 85000);
      expect(checkout.expiresAt, DateTime.utc(2026, 12, 26, 17, 30));
      expect(checkout.checkoutUrl, address);
    });

    test('reads an amount that arrives as a number', () {
      final checkout = PaymentCheckout.fromJson({
        'reference': 'R-41',
        'status': 'pending',
        'amount': 85000,
        'expires_at': '2026-12-26T17:30:00Z',
        'checkout_url': 'https://checkout.example/p/',
      });

      expect(checkout.amount, 85000);
    });
  });

  group('ReservationFilters.toQueryParameters', () {
    test('sends nothing when no filter is set', () {
      expect(const ReservationFilters().toQueryParameters(), isEmpty);
    });

    test('sends only the filter that is set', () {
      const filters = ReservationFilters(cedula: '1094123456');

      expect(filters.toQueryParameters(), {'cedula': '1094123456'});
    });

    test('leaves out a filter that is blank', () {
      const filters = ReservationFilters(cedula: '   ', status: '');

      expect(filters.toQueryParameters(), isEmpty);
    });

    test('sends the order and leaves out a text to search by that is '
        'blank', () {
      const blank = ReservationFilters(search: '   ', sort: 'service_day');
      const filled = ReservationFilters(search: ' ana ', sort: 'newest');

      expect(blank.toQueryParameters(), {'sort': 'service_day'});
      expect(filled.toQueryParameters(), {'search': 'ana', 'sort': 'newest'});
    });

    test('sends every filter with the name the API gives it and the days as '
        'AAAA-MM-DD', () {
      final filters = ReservationFilters(
        cedula: ' 1094123456 ',
        serviceId: 83,
        status: 'live',
        dateFrom: DateTime(2027, 1, 5),
        dateTo: DateTime(2027, 1, 31),
        createdFrom: DateTime(2026, 12, 1),
        createdTo: DateTime(2026, 12, 26),
      );

      expect(filters.toQueryParameters(), {
        'cedula': '1094123456',
        'service_id': '83',
        'status': 'live',
        'date_from': '2027-01-05',
        'date_to': '2027-01-31',
        'created_from': '2026-12-01',
        'created_to': '2026-12-26',
      });
    });
  });
}
