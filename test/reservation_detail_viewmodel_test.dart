import 'dart:async';
import 'dart:convert';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/services/reservation_service.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/utils/date_formatter.dart';
import 'package:ecotur_app/view_models/payment_viewmodel.dart';
import 'package:ecotur_app/view_models/reservation_detail_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart';
import 'catalog_service_test.dart' show jsonAnswer;
import 'checkout_viewmodel_test.dart'
    show answered, checkoutJson, checkoutUrl, rejected, reservationJson;
import 'models_test.dart' show paymentJson, unapprovedPaymentJson;
import 'payment_viewmodel_test.dart' show listedReservation;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

/// The reservation of [reservationJson] as the API gives it when it is asked
/// for by its id: in the state [status], with [payments] and with the ones
/// that were not approved, [unapproved].
Map<String, dynamic> ownReservationJson(
  String status, {
  List<Map<String, dynamic>> payments = const [],
  List<Map<String, dynamic>> unapproved = const [],
}) => {
  ...reservationJson(),
  'status': status,
  'service_name': 'Paquete 8',
  'created_at': '2027-01-10T15:00:00Z',
  'payments': payments,
  'unapproved_payments': unapproved,
};

/// The reservation of [ownReservationJson] in the state [status], which the
/// API lets its tourist cancel giving back [refund].
Map<String, dynamic> cancellableJson(
  String status,
  String refund, {
  List<Map<String, dynamic>> payments = const [],
  List<Map<String, dynamic>> unapproved = const [],
}) => {
  ...ownReservationJson(status, payments: payments, unapproved: unapproved),
  'can_cancel': true,
  'refund_if_cancelled': refund,
};

/// That reservation once cancelled, with what is owed for it, [refundAmount],
/// and when it was given back, [refundedAt].
Map<String, dynamic> cancelledJson({
  String? refundAmount,
  String? refundedAt,
}) => {
  ...ownReservationJson('cancelled'),
  'can_cancel': false,
  'refund_if_cancelled': null,
  'refund_amount': refundAmount,
  'refunded_at': refundedAt,
};

/// A reservation for the day [date] that the API does not let cancel, as in
/// a row of the list.
Reservation reservationOn(
  DateTime date, {
  int id = 77,
  String status = 'confirmed',
}) => Reservation.fromJson({
  ...ownReservationJson(status),
  'id': id,
  'reservation_date': formatApiDate(date),
});

void main() {
  /// The id of the reservation the page is about.
  const reservationId = 77;

  late MockReservationService reservationService;
  late MockUrlOpenerService urlOpener;
  late SessionService session;
  late ReservationDetailViewModel viewModel;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    reservationService = MockReservationService();
    urlOpener = MockUrlOpenerService();
    // A session of its own, signed in: a double would not tell its listeners.
    session = SessionService();
    await session.establishSession(tokenWith({'role': 'tourist'}));
    viewModel = ReservationDetailViewModel(
      reservationService,
      urlOpener,
      session,
      reservationId: reservationId,
    );
  });

  tearDown(() => viewModel.dispose());

  /// Makes the API answer [reservation] when it is asked for by its id;
  /// `null` when the tourist has none.
  void apiHas(Map<String, dynamic>? reservation) {
    when(reservationService.fetchOneOfMine(any)).thenAnswer(
      (_) async =>
          reservation == null ? null : Reservation.fromJson(reservation),
    );
  }

  group('load', () {
    test('brings the reservation of the address, with its payments', () async {
      apiHas(ownReservationJson('confirmed', payments: [paymentJson()]));

      await viewModel.load();

      expect(viewModel.reservation?.id, reservationId);
      expect(viewModel.reservation?.serviceName, 'Paquete 8');
      expect(viewModel.payments.single.reference, 'R-41-1');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.isNotFound, isFalse);
      expect(viewModel.errorMessage, isNull);
      // A confirmed reservation has nothing left to pay.
      expect(viewModel.payment, isNull);
      verify(reservationService.fetchOneOfMine(reservationId)).called(1);
    });

    test('is loading until the API answers', () async {
      final answer = Completer<Reservation?>();
      when(
        reservationService.fetchOneOfMine(any),
      ).thenAnswer((_) => answer.future);

      final loading = viewModel.load();

      expect(viewModel.isLoading, isTrue);
      expect(viewModel.reservation, isNull);

      answer.complete(listedReservation('confirmed'));
      await loading;

      expect(viewModel.isLoading, isFalse);
    });

    test('says it is not found when the tourist has none with that id, and '
        'that is not an error', () async {
      apiHas(null);

      await viewModel.load();

      expect(viewModel.isNotFound, isTrue);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservation, isNull);
      expect(viewModel.isLoading, isFalse);
    });

    test('that fails says what the API said, and trying again brings the '
        'reservation', () async {
      when(
        reservationService.fetchOneOfMine(any),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));

      await viewModel.load();

      expect(viewModel.errorMessage, 'Sin respuesta.');
      expect(viewModel.isNotFound, isFalse);
      expect(viewModel.isLoading, isFalse);

      apiHas(ownReservationJson('expired'));
      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservation?.status, 'expired');
    });

    test('leaves the payments empty when a confirmed reservation has '
        'none', () async {
      apiHas(ownReservationJson('confirmed'));

      await viewModel.load();

      expect(viewModel.reservation?.status, 'confirmed');
      expect(viewModel.payments, isEmpty);
    });

    test('brings a payment without a date and one that has to be given back, '
        'also in an expired reservation', () async {
      apiHas(
        ownReservationJson(
          'expired',
          payments: [
            paymentJson({'settled_at': null, 'refund_due': true}),
          ],
        ),
      );

      await viewModel.load();

      expect(viewModel.payments.single.settledAt, isNull);
      expect(viewModel.payments.single.refundDue, isTrue);
      expect(viewModel.payment, isNull);
    });
  });

  group('a reservation that waits for its payment', () {
    /// Pays the reservation from its page.
    Future<void> payIt() async {
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) async => answered(checkoutJson()));
      when(urlOpener.open(any)).thenAnswer((_) async => true);
      await viewModel.pay();
    }

    test('can be paid, with nothing asked for yet', () async {
      apiHas(ownReservationJson('pending'));

      await viewModel.load();

      expect(viewModel.payment?.stage, PaymentStage.idle);
      expect(viewModel.payment?.reservation.id, reservationId);
      expect(viewModel.hasReturnedFromPaying, isFalse);
      verifyNever(reservationService.createPayment(any));
    });

    test('once the API says it is confirmed shows it so, with the payment '
        'that confirmed it, which came in the same answer', () async {
      apiHas(ownReservationJson('pending'));
      await viewModel.load();
      await payIt();
      apiHas(ownReservationJson('confirmed', payments: [paymentJson()]));

      await viewModel.payment?.refresh();

      expect(viewModel.reservation?.status, 'confirmed');
      expect(viewModel.payments.single.reference, 'R-41-1');
      verify(reservationService.fetchOneOfMine(reservationId)).called(2);
    });

    test('says nothing of the transaction the tourist came back with once '
        'they pay again; if the reservation is loaded again, only that an '
        'attempt was not approved', () async {
      final back = ReservationDetailViewModel(
        reservationService,
        urlOpener,
        session,
        reservationId: reservationId,
        returnedTransactionId: '1234-1-1',
      );
      addTearDown(back.dispose);
      apiHas(
        ownReservationJson(
          'pending',
          unapproved: [unapprovedPaymentJson('1234-1-1')],
        ),
      );
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) async => answered(checkoutJson()));
      when(urlOpener.open(any)).thenAnswer((_) async => true);

      await back.load();
      expect(back.payment?.stage, PaymentStage.notApproved);

      await back.pay();
      await session.destroySession();
      await session.establishSession(tokenWith({'role': 'tourist'}));
      await pumpEventQueue();

      expect(back.payment?.stage, PaymentStage.attemptNotApproved);
      // Where the payment goes on a phone does not change under the person.
      expect(back.hasReturnedFromPaying, isTrue);
    });
  });

  group('a reservation that was just created', () {
    late ReservationDetailViewModel created;

    setUp(() {
      created = ReservationDetailViewModel(
        reservationService,
        urlOpener,
        session,
        reservationId: reservationId,
        newReservation: Reservation.fromJson(reservationJson()),
      );
      addTearDown(created.dispose);
    });

    test('is here from the start, without asking the API for it and without '
        'paying it by itself', () async {
      expect(created.reservation?.id, reservationId);
      expect(created.payment?.stage, PaymentStage.idle);

      await created.load();

      expect(created.isLoading, isFalse);
      expect(created.payment?.stage, PaymentStage.idle);
      verifyNever(reservationService.fetchOneOfMine(any));
      verifyNever(reservationService.createPayment(any));
    });

    test('stays when asking for its payment fails, and trying again asks '
        'only for the payment', () async {
      when(reservationService.createPayment(any)).thenAnswer(
        (_) async => rejected('No recibimos respuesta del servidor.'),
      );
      when(urlOpener.open(any)).thenAnswer((_) async => true);

      await created.pay();

      expect(created.reservation?.id, reservationId);
      expect(created.payment?.stage, PaymentStage.failed);
      expect(
        created.payment?.errorMessage,
        'No recibimos respuesta del servidor.',
      );
      verifyNever(urlOpener.open(any));

      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) async => answered(checkoutJson()));
      await created.pay();

      expect(created.payment?.stage, PaymentStage.opened);
      verify(reservationService.createPayment(reservationId)).called(2);
      verify(urlOpener.open(checkoutUrl)).called(1);
      verifyNever(reservationService.createReservation(any, any));
      verifyNever(reservationService.fetchOneOfMine(any));
    });
  });

  test('a confirmed reservation the tourist comes back to has its payment '
      'settled, and without coming back it has none', () async {
    apiHas(ownReservationJson('confirmed'));
    final back = ReservationDetailViewModel(
      reservationService,
      urlOpener,
      session,
      reservationId: reservationId,
      returnedTransactionId: '1234-1-1',
    );
    addTearDown(back.dispose);

    await back.load();
    await viewModel.load();

    expect(back.payment?.stage, PaymentStage.settled);
    expect(viewModel.payment, isNull);
  });

  group('cancelling', () {
    /// Makes the API answer [result] when the reservation is cancelled.
    void cancellingAnswers(Map<String, dynamic> result) {
      when(
        reservationService.cancelReservation(any, any),
      ).thenAnswer((_) async => result);
    }

    /// What the API answers when it cancels the reservation.
    final cancelled = answered({
      'id': reservationId,
      'status': 'cancelled',
      'refund_amount': '0.00',
    });

    test('sends the amount as the API wrote it, reads the reservation again '
        'and closes its payment', () async {
      apiHas(cancellableJson('pending', '0.00'));
      await viewModel.load();
      expect(viewModel.canCancel, isTrue);
      expect(viewModel.payment, isNotNull);
      cancellingAnswers(cancelled);
      apiHas(cancelledJson());

      await viewModel.cancel('0.00');

      verify(
        reservationService.cancelReservation(reservationId, '0.00'),
      ).called(1);
      verify(reservationService.fetchOneOfMine(reservationId)).called(2);
      expect(viewModel.reservation?.status, 'cancelled');
      expect(viewModel.payment, isNull);
      expect(viewModel.canCancel, isFalse);
      expect(viewModel.isCancelling, isFalse);
      expect(viewModel.wasJustCancelled, isTrue);
      expect(viewModel.cancelErrorMessage, isNull);
    });

    test(
      'takes the notice of a payment that was not approved with it',
      () async {
        final back = ReservationDetailViewModel(
          reservationService,
          urlOpener,
          session,
          reservationId: reservationId,
          returnedTransactionId: '1234-1-1',
        );
        addTearDown(back.dispose);
        apiHas(
          cancellableJson(
            'pending',
            '0.00',
            unapproved: [unapprovedPaymentJson('1234-1-1')],
          ),
        );
        await back.load();
        expect(back.payment?.stage, PaymentStage.notApproved);
        cancellingAnswers(cancelled);
        apiHas(cancelledJson());

        await back.cancel('0.00');

        expect(back.reservation?.status, 'cancelled');
        expect(back.payment, isNull);
      },
    );

    test(
      'while it runs, neither cancels again nor asks for a payment',
      () async {
        apiHas(cancellableJson('pending', '0.00'));
        await viewModel.load();
        final answer = Completer<Map<String, dynamic>>();
        when(
          reservationService.cancelReservation(any, any),
        ).thenAnswer((_) => answer.future);

        final cancelling = viewModel.cancel('0.00');
        expect(viewModel.isCancelling, isTrue);
        await viewModel.cancel('0.00');
        await viewModel.pay();
        apiHas(cancelledJson());
        answer.complete(cancelled);
        await cancelling;

        verify(reservationService.cancelReservation(any, any)).called(1);
        verifyNever(reservationService.createPayment(any));
      },
    );

    test('sends what the person read, also when the API has said another '
        'amount since', () async {
      apiHas(
        cancellableJson(
          'pending',
          '0.00',
          unapproved: [unapprovedPaymentJson('1234-1-1')],
        ),
      );
      await viewModel.load();
      apiHas(cancellableJson('confirmed', '68000.00'));
      await viewModel.payment?.refresh();
      expect(viewModel.reservation?.refundIfCancelled, '68000.00');
      cancellingAnswers(rejected('El valor cambió.', statusCode: 409));

      await viewModel.cancel('0.00');

      verify(
        reservationService.cancelReservation(reservationId, '0.00'),
      ).called(1);
    });

    test('that gets a 409 says what the API said and shows the amount it has '
        'now', () async {
      apiHas(cancellableJson('confirmed', '68000.00'));
      await viewModel.load();
      cancellingAnswers(rejected('El valor cambió.', statusCode: 409));
      apiHas(cancellableJson('confirmed', '0.00'));

      await viewModel.cancel('68000.00');

      expect(viewModel.cancelErrorMessage, 'El valor cambió.');
      expect(viewModel.reservation?.status, 'confirmed');
      expect(viewModel.reservation?.refundIfCancelled, '0.00');
      expect(viewModel.canCancel, isTrue);
      expect(viewModel.wasJustCancelled, isFalse);
      expect(viewModel.isCancelling, isFalse);
    });

    test('without an answer says so and changes nothing', () async {
      apiHas(cancellableJson('pending', '0.00'));
      await viewModel.load();
      cancellingAnswers(rejected('No recibimos respuesta del servidor.'));

      await viewModel.cancel('0.00');

      expect(
        viewModel.cancelErrorMessage,
        'No recibimos respuesta del servidor.',
      );
      expect(viewModel.reservation?.status, 'pending');
      expect(viewModel.payment?.stage, PaymentStage.idle);
      expect(viewModel.canCancel, isTrue);
      expect(viewModel.isCancelling, isFalse);
      verify(reservationService.fetchOneOfMine(reservationId)).called(1);
    });

    test('that works says so also when the reservation cannot be read again, '
        'offers no way to pay it, and trying again brings it', () async {
      const notRead =
          'Tu reserva quedó cancelada, pero no pudimos volver a cargarla.';
      apiHas(cancellableJson('pending', '0.00'));
      await viewModel.load();
      cancellingAnswers(cancelled);
      when(
        reservationService.fetchOneOfMine(any),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));

      await viewModel.cancel('0.00');

      expect(viewModel.errorMessage, notRead);
      expect(viewModel.reservation, isNull);
      expect(viewModel.payment, isNull);

      await viewModel.load();
      expect(viewModel.errorMessage, notRead);

      apiHas(cancelledJson());
      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservation?.status, 'cancelled');
      expect(viewModel.wasJustCancelled, isTrue);
    });

    test('is not offered with a payment on its way, and it is once the API '
        'gives it as not approved', () async {
      final back = ReservationDetailViewModel(
        reservationService,
        urlOpener,
        session,
        reservationId: reservationId,
        returnedTransactionId: '1234-1-1',
      );
      addTearDown(back.dispose);
      apiHas(cancellableJson('pending', '0.00'));
      await back.load();
      expect(back.payment?.stage, PaymentStage.confirming);
      expect(back.canCancel, isFalse);

      await back.cancel('0.00');
      verifyNever(reservationService.cancelReservation(any, any));

      apiHas(
        cancellableJson(
          'pending',
          '0.00',
          unapproved: [unapprovedPaymentJson('1234-1-1')],
        ),
      );
      await back.payment?.refresh();
      expect(back.canCancel, isTrue);

      // On the way to the payment page there is one again.
      final checkout = Completer<Map<String, dynamic>>();
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) => checkout.future);
      when(urlOpener.open(any)).thenAnswer((_) async => true);
      final paying = back.pay();
      expect(back.canCancel, isFalse);
      checkout.complete(answered(checkoutJson()));
      await paying;
      expect(back.payment?.stage, PaymentStage.opened);
      expect(back.canCancel, isFalse);
    });

    test('is too late for an active reservation for today, and there is '
        'nothing to say of one for yesterday or of a cancelled one', () async {
      final today = todayInColombia();
      final yesterday = DateTime(today.year, today.month, today.day - 1);

      /// Whether the page of [reservation] says that it is too late.
      Future<bool> isTooLate(Reservation reservation) async {
        when(
          reservationService.fetchOneOfMine(any),
        ).thenAnswer((_) async => reservation);
        final page = ReservationDetailViewModel(
          reservationService,
          urlOpener,
          session,
          reservationId: reservationId,
        );
        addTearDown(page.dispose);
        await page.load();
        expect(page.canCancel, isFalse);
        return page.isTooLateToCancel;
      }

      expect(await isTooLate(reservationOn(today)), isTrue);
      expect(await isTooLate(reservationOn(today, status: 'pending')), isTrue);
      expect(await isTooLate(reservationOn(yesterday)), isFalse);
      expect(
        await isTooLate(reservationOn(today, status: 'cancelled')),
        isFalse,
      );
    });

    test('is forgotten when the session closes before the API '
        'answers', () async {
      apiHas(cancellableJson('confirmed', '68000.00'));
      await viewModel.load();
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservationService.cancelReservation(any, any),
      ).thenAnswer((_) => answer.future);

      final cancelling = viewModel.cancel('68000.00');
      await session.expire();
      answer.complete(rejected('Tu sesión terminó.', statusCode: 401));
      await cancelling;

      expect(viewModel.isCancelling, isFalse);
      expect(viewModel.cancelErrorMessage, isNull);
      expect(viewModel.reservation, isNull);
    });
  });

  group('the session', () {
    test('without one nothing is asked for, and signing in brings the '
        'reservation', () async {
      await session.destroySession();
      apiHas(ownReservationJson('confirmed'));

      await viewModel.load();

      expect(viewModel.needsSignIn, isTrue);
      expect(viewModel.isLoading, isFalse);
      verifyNever(reservationService.fetchOneOfMine(any));

      await session.establishSession(tokenWith({'role': 'tourist'}));
      await pumpEventQueue();

      expect(viewModel.needsSignIn, isFalse);
      expect(viewModel.reservation?.id, reservationId);
      verify(reservationService.fetchOneOfMine(reservationId)).called(1);
    });

    test('that closes takes the reservation and its payment with it', () async {
      apiHas(ownReservationJson('pending'));
      await viewModel.load();
      expect(viewModel.payment, isNotNull);

      await session.expire();

      expect(viewModel.needsSignIn, isTrue);
      expect(viewModel.reservation, isNull);
      expect(viewModel.payment, isNull);
      expect(viewModel.payments, isEmpty);
    });

    test('that closes while the reservation is on its way leaves out the '
        'answer', () async {
      final answer = Completer<Reservation?>();
      when(
        reservationService.fetchOneOfMine(any),
      ).thenAnswer((_) => answer.future);

      final loading = viewModel.load();
      await session.expire();
      answer.complete(listedReservation('confirmed'));
      await loading;

      expect(viewModel.reservation, isNull);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
    });
  });

  // The real ReservationService and the real HTTP client run here: the
  // network is the only thing doubled.
  group('over the real service', () {
    late MockClient network;

    setUpAll(() {
      dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
    });

    setUp(() {
      network = MockClient();
    });

    /// Loads the page while the API answers [statusCode] with [body], and
    /// gives back the ViewModel and the address that was asked for.
    Future<(ReservationDetailViewModel, Uri)> loadWith(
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
      final overTheWire = ReservationDetailViewModel(
        ReservationService(),
        urlOpener,
        session,
        reservationId: reservationId,
      );
      addTearDown(overTheWire.dispose);
      await http.runWithClient(overTheWire.load, () => network);
      return (overTheWire, asked);
    }

    test('asks for the reservation at its own route', () async {
      final (loaded, asked) = await loadWith(
        200,
        ownReservationJson('confirmed', payments: [paymentJson()]),
      );

      expect(asked.path, '/reservas/mias/$reservationId');
      expect(loaded.reservation?.id, reservationId);
      expect(loaded.payments, hasLength(1));
    });

    test('paying a reservation that was just created asks for its payment at '
        'its own route, and for nothing else', () async {
      final asked = <Uri>[];
      when(
        network.post(
          any,
          headers: anyNamed('headers'),
          body: anyNamed('body'),
          encoding: anyNamed('encoding'),
        ),
      ).thenAnswer((invocation) async {
        asked.add(invocation.positionalArguments.first as Uri);
        return jsonAnswer(201, checkoutJson());
      });
      when(urlOpener.open(any)).thenAnswer((_) async => true);
      final overTheWire = ReservationDetailViewModel(
        ReservationService(),
        urlOpener,
        session,
        reservationId: reservationId,
        newReservation: Reservation.fromJson(reservationJson()),
      );
      addTearDown(overTheWire.dispose);

      await http.runWithClient(overTheWire.pay, () => network);

      expect(asked.single.path, '/reservas/$reservationId/pagos');
      verify(urlOpener.open(checkoutUrl)).called(1);
      verifyNever(network.get(any, headers: anyNamed('headers')));
    });

    test('cancelling sends to its own route the amount as text, as the API '
        'wrote it', () async {
      late Uri asked;
      late Object? sent;
      when(network.get(any, headers: anyNamed('headers'))).thenAnswer(
        (_) async => jsonAnswer(200, cancellableJson('confirmed', '68000.00')),
      );
      when(
        network.patch(
          any,
          headers: anyNamed('headers'),
          body: anyNamed('body'),
          encoding: anyNamed('encoding'),
        ),
      ).thenAnswer((invocation) async {
        asked = invocation.positionalArguments.first as Uri;
        sent = json.decode(invocation.namedArguments[#body] as String);
        return jsonAnswer(200, {
          'id': reservationId,
          'status': 'cancelled',
          'refund_amount': '68000.00',
        });
      });
      final overTheWire = ReservationDetailViewModel(
        ReservationService(),
        urlOpener,
        session,
        reservationId: reservationId,
      );
      addTearDown(overTheWire.dispose);

      await http.runWithClient(() async {
        await overTheWire.load();
        await overTheWire.cancel(overTheWire.reservation!.refundIfCancelled!);
      }, () => network);

      expect(asked.path, '/reservas/$reservationId/cancelar');
      expect(sent, {'expected_refund': '68000.00'});
      expect(overTheWire.wasJustCancelled, isTrue);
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
