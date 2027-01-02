import 'dart:async';
import 'dart:convert';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/services/reservation_service.dart';
import 'package:ecotur_app/view_models/admin_reservation_detail_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart';
import 'catalog_service_test.dart' show jsonAnswer;
import 'checkout_viewmodel_test.dart' show answered, rejected;
import 'models_test.dart' show adminDetailJson, auditJson;
import 'ui_render_test.mocks.dart';

// The service is doubled; the ViewModel is the real one. The last group runs
// the real service too, with only the network doubled.

/// The receipt the tests record a refund with.
const receipt = 'Nequi M-48213';

/// A cancelled reservation whose tourist is still owed $68.000.
Map<String, dynamic> owedJson({
  List<Map<String, dynamic>> payments = const [],
  List<Map<String, dynamic>> auditTrail = const [],
}) => adminDetailJson(
  changes: {'status': 'cancelled', 'refund_amount': '68000.00'},
  payments: payments,
  auditTrail: auditTrail,
);

/// The change that records a refund, made by an administrator.
Map<String, dynamic> refundAuditJson() => auditJson('Reservation', 'UPDATE', {
  'refunded_at': {'old': null, 'new': '2027-01-02T20:10:00Z'},
  'refund_receipt': {'old': null, 'new': receipt},
}, performedBy: '1090555444');

/// What the API answers right after recording the refund.
Map<String, dynamic> recordedJson() => {
  'id': 41,
  'refund_amount': '68000.00',
  'refunded_at': '2027-01-02T20:10:00Z',
  'refund_receipt': receipt,
};

/// The reservation of [owedJson] once its refund is recorded with [recordedWith].
Map<String, dynamic> refundedJson({
  String recordedWith = receipt,
  List<Map<String, dynamic>> auditTrail = const [],
}) => adminDetailJson(
  changes: {
    'status': 'cancelled',
    'refund_amount': '68000.00',
    'refunded_at': '2027-01-02T20:10:00Z',
    'refund_receipt': recordedWith,
  },
  auditTrail: auditTrail,
);

void main() {
  const reservationId = 41;

  late MockReservationService reservationService;
  late AdminReservationDetailViewModel viewModel;

  setUp(() {
    reservationService = MockReservationService();
    viewModel = AdminReservationDetailViewModel(
      reservationService,
      reservationId: reservationId,
    );
  });

  tearDown(() => viewModel.dispose());

  /// Makes the API describe the reservation as [json] from now on.
  void apiHas(Map<String, dynamic> json) {
    when(
      reservationService.fetchOne(reservationId),
    ).thenAnswer((_) async => AdminReservationDetail.fromJson(json));
  }

  /// Makes every later read of the reservation fail.
  void readingFails() {
    when(
      reservationService.fetchOne(reservationId),
    ).thenAnswer((_) async => throw Exception('Sin respuesta.'));
  }

  /// Makes the API answer [result] to recording a refund.
  void recordingAnswers(Map<String, dynamic> result) {
    when(
      reservationService.recordRefund(any, any),
    ).thenAnswer((_) async => result);
  }

  group('the reservation', () {
    test('that does not exist is told apart from a failure', () async {
      when(
        reservationService.fetchOne(reservationId),
      ).thenAnswer((_) async => null);

      await viewModel.load();

      expect(viewModel.isNotFound, isTrue);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservation, isNull);
    });

    test('that fails to load says why, and can be tried again', () async {
      readingFails();
      await viewModel.load();
      expect(viewModel.errorMessage, 'Sin respuesta.');
      expect(viewModel.isNotFound, isFalse);

      apiHas(adminDetailJson());
      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservation?.id, reservationId);
    });

    test('without a refund has nothing to tell of it', () async {
      apiHas(adminDetailJson());

      await viewModel.load();

      expect(viewModel.hasRefundToTell, isFalse);
    });
  });

  group('the history', () {
    /// The words of the only change of a reservation: what, and who.
    Future<(String, String)> wordsOf(Map<String, dynamic> change) async {
      apiHas(adminDetailJson(auditTrail: [change]));
      await viewModel.load();
      final only = viewModel.history.single;
      return (only.what, only.who);
    }

    for (final (change, what) in [
      (
        auditJson('Reservation', 'CREATE', {'status': 'pending'}),
        'Reserva creada',
      ),
      (
        auditJson('PaymentAttempt', 'CREATE', {'status': 'pending'}),
        'Pago iniciado',
      ),
      (
        auditJson('Reservation', 'UPDATE', {
          'status': {'old': 'pending', 'new': 'confirmed'},
        }),
        'Reserva: Pendiente de pago → Confirmada',
      ),
      (
        auditJson('Reservation', 'UPDATE', {
          'status': {'old': 'confirmed', 'new': 'cancelled'},
          'refund_amount': {'old': null, 'new': '68000.00'},
        }),
        'Reserva: Confirmada → Cancelada',
      ),
      (
        auditJson('PaymentAttempt', 'UPDATE', {
          'status': {'old': 'pending', 'new': 'approved'},
          'payment_method': {'old': null, 'new': 'NEQUI'},
        }),
        'Pago: Sin resultado → Aprobado',
      ),
      // A second transaction of the same attempt is stored with its outcome.
      (
        auditJson('PaymentAttempt', 'CREATE', {'status': 'declined'}),
        'Pago: Rechazado',
      ),
      (refundAuditJson(), 'Devolución registrada'),
      // One the client does not know shows none of its data.
      (
        auditJson('Reservation', 'UPDATE', {
          'party_size_snapshot': {'old': 4, 'new': 6},
        }),
        'Reserva: Actualización',
      ),
      (auditJson('Reservation', 'UPDATE', null), 'Reserva: Actualización'),
    ]) {
      test('says "$what"', () async {
        expect((await wordsOf(change)).$1, what);
      });
    }

    for (final (performedBy, who) in [
      ('system', 'Sistema'),
      ('1094123456', 'El turista'),
      ('1090555444', '1090555444'),
    ]) {
      test('says that $performedBy is "$who"', () async {
        final change = auditJson('Reservation', 'CREATE', {
          'status': 'pending',
        }, performedBy: performedBy);

        expect((await wordsOf(change)).$2, who);
      });
    }

    test('shows the three newest, the last one first, and then all of them '
        'without asking again', () async {
      apiHas(
        adminDetailJson(
          auditTrail: [
            for (var day = 1; day <= 5; day++)
              auditJson('Reservation', 'CREATE', {
                'status': 'pending',
              }, timestamp: '2027-01-0${day}T15:00:00Z'),
          ],
        ),
      );
      await viewModel.load();
      List<int> days() => [
        for (final change in viewModel.history) change.when.toUtc().day,
      ];

      expect(days(), [5, 4, 3]);
      expect(viewModel.hasMoreHistory, isTrue);

      viewModel.showWholeHistory();

      expect(days(), [5, 4, 3, 2, 1]);
      expect(viewModel.hasMoreHistory, isFalse);
      verify(reservationService.fetchOne(reservationId)).called(1);
    });
  });

  group('recording the refund', () {
    setUp(() async {
      apiHas(owedJson());
      await viewModel.load();
      clearInteractions(reservationService);
    });

    test('says how much is owed before it', () {
      expect(viewModel.isRefundPending, isTrue);
      expect(viewModel.isRefundDone, isFalse);
      expect(viewModel.refundAmount, 68000);
    });

    test('sends the receipt without the spaces around it, and brings the '
        'history up to date', () async {
      recordingAnswers(answered(recordedJson()));
      apiHas(refundedJson(auditTrail: [refundAuditJson()]));

      await viewModel.recordRefund('  $receipt ');

      verify(reservationService.recordRefund(reservationId, receipt)).called(1);
      verify(reservationService.fetchOne(reservationId)).called(1);
      expect(viewModel.isRefundPending, isFalse);
      expect(viewModel.isRefundDone, isTrue);
      expect(viewModel.refundReceipt, receipt);
      expect(viewModel.history.single.what, 'Devolución registrada');
      expect(viewModel.isRecording, isFalse);
    });

    test('shows what the API answered when the reservation cannot be read '
        'again, and never offers to record it twice', () async {
      recordingAnswers(answered(recordedJson()));
      readingFails();

      await viewModel.recordRefund(receipt);

      expect(viewModel.isRefundDone, isTrue);
      expect(viewModel.isRefundPending, isFalse);
      expect(viewModel.refundReceipt, receipt);
      expect(viewModel.refundedAt, DateTime.utc(2027, 1, 2, 20, 10));
      expect(viewModel.refundErrorMessage, isNull);

      await viewModel.recordRefund(receipt);

      verify(reservationService.recordRefund(any, any)).called(1);
    });

    test('counts as done a 200 whose body could not be read', () async {
      recordingAnswers(rejected('Ilegible.', statusCode: 200));
      readingFails();

      await viewModel.recordRefund(receipt);

      expect(viewModel.isRefundPending, isFalse);
      expect(viewModel.refundReceipt, receipt);
      expect(viewModel.refundErrorMessage, isNull);
    });

    test('after a 409 says the message of the API and shows what the API has '
        'now', () async {
      recordingAnswers(rejected('Ya se hizo.', statusCode: 409));
      apiHas(refundedJson(recordedWith: 'Nequi M-1'));

      await viewModel.recordRefund(receipt);

      expect(viewModel.refundErrorMessage, 'Ya se hizo.');
      expect(viewModel.isRefundPending, isFalse);
      expect(viewModel.refundReceipt, 'Nequi M-1');
    });

    test('after a 422 says why under the field, until it is changed', () async {
      recordingAnswers({
        ...rejected('Es muy largo.', statusCode: 422),
        'field': 'refund_receipt',
      });

      await viewModel.recordRefund(receipt);

      expect(viewModel.receiptError, 'Es muy largo.');
      expect(viewModel.refundErrorMessage, isNull);
      expect(viewModel.isRefundPending, isTrue);
      verifyNever(reservationService.fetchOne(any));

      viewModel.clearReceiptError();

      expect(viewModel.receiptError, isNull);
    });

    for (final (name, result) in [
      ('without an answer', rejected('Sin respuesta.')),
      ('after a 500', rejected('Sin respuesta.', statusCode: 500)),
    ]) {
      test('$name says it, and can be tried again', () async {
        recordingAnswers(result);

        await viewModel.recordRefund(receipt);

        expect(viewModel.refundErrorMessage, 'Sin respuesta.');
        expect(viewModel.isRefundPending, isTrue);
        expect(viewModel.isRecording, isFalse);

        recordingAnswers(answered(recordedJson()));
        apiHas(refundedJson());
        await viewModel.recordRefund(receipt);

        expect(viewModel.refundErrorMessage, isNull);
        expect(viewModel.isRefundDone, isTrue);
      });
    }

    test('does not send a blank receipt, and says it', () async {
      await viewModel.recordRefund('   ');

      expect(viewModel.receiptError, isNotNull);
      verifyNever(reservationService.recordRefund(any, any));
    });

    test('sends nothing with a second tap while it runs', () async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservationService.recordRefund(any, any),
      ).thenAnswer((_) => answer.future);

      final first = viewModel.recordRefund(receipt);
      expect(viewModel.isRecording, isTrue);
      await viewModel.recordRefund(receipt);
      answer.complete(answered(recordedJson()));
      await first;

      verify(reservationService.recordRefund(any, any)).called(1);
    });
  });

  group('over the wire', () {
    late MockClient network;

    setUp(() {
      dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
      SharedPreferences.setMockInitialValues({});
      network = MockClient();
    });

    /// A page over the real service, for which the API answers [body] with
    /// [statusCode] when the reservation is asked for, and where it was asked.
    Future<(AdminReservationDetailViewModel, Uri)> loadWith(
      int statusCode,
      Object body,
    ) async {
      late Uri asked;
      when(network.get(any, headers: anyNamed('headers'))).thenAnswer((
        invocation,
      ) async {
        asked = invocation.positionalArguments.first as Uri;
        return jsonAnswer(statusCode, body);
      });
      final overTheWire = AdminReservationDetailViewModel(
        ReservationService(),
        reservationId: reservationId,
      );
      addTearDown(overTheWire.dispose);
      await http.runWithClient(overTheWire.load, () => network);
      return (overTheWire, asked);
    }

    test('asks for the reservation, and sends the refund, at their own '
        'routes', () async {
      final (loaded, asked) = await loadWith(200, owedJson());
      expect(asked.path, '/reservas/41');

      late Uri patched;
      late Object? sent;
      when(
        network.patch(
          any,
          headers: anyNamed('headers'),
          body: anyNamed('body'),
          encoding: anyNamed('encoding'),
        ),
      ).thenAnswer((invocation) async {
        patched = invocation.positionalArguments.first as Uri;
        sent = json.decode(invocation.namedArguments[#body] as String);
        return jsonAnswer(200, recordedJson());
      });
      await http.runWithClient(
        () => loaded.recordRefund(receipt),
        () => network,
      );

      expect(patched.path, '/reservas/41/devolucion');
      expect(sent, {'refund_receipt': receipt});
      expect(loaded.isRefundDone, isTrue);
    });

    for (final statusCode in [404, 422]) {
      test('a $statusCode is a reservation that is not found', () async {
        final (loaded, _) = await loadWith(statusCode, {
          'detail': 'Reserva no encontrada.',
        });

        expect(loaded.isNotFound, isTrue);
        expect(loaded.errorMessage, isNull);
      });
    }

    test('any other failure is an error, with the message of the '
        'API', () async {
      final (loaded, _) = await loadWith(500, {'detail': 'Error interno.'});

      expect(loaded.isNotFound, isFalse);
      expect(loaded.errorMessage, 'Error interno.');
    });
  });
}
