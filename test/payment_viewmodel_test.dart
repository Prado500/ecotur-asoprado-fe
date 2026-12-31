import 'dart:async';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/services/reservation_service.dart';
import 'package:ecotur_app/view_models/payment_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart';
import 'catalog_service_test.dart' show jsonAnswer;
import 'checkout_viewmodel_test.dart'
    show answered, checkoutJson, checkoutUrl, rejected, reservationJson;
import 'models_test.dart' show unapprovedPaymentJson;
import 'ui_render_test.mocks.dart';

/// The reservation of [reservationJson] as the tourist's own list gives it,
/// in the state [status]. With [unapproved], the transactions that were not
/// approved, it is as the API gives it when it is asked for by its id.
Reservation listedReservation(
  String status, {
  int id = 77,
  List<String?> unapproved = const [],
}) => Reservation.fromJson({
  ...reservationJson(id: id),
  'status': status,
  'service_name': 'Paquete 8',
  'unapproved_payments': [
    for (final transactionId in unapproved)
      unapprovedPaymentJson(transactionId),
  ],
});

void main() {
  /// The id of the reservation to pay.
  const reservationId = 77;

  late MockReservationService reservationService;
  late MockUrlOpenerService urlOpener;
  late PaymentViewModel viewModel;

  setUp(() {
    reservationService = MockReservationService();
    urlOpener = MockUrlOpenerService();
    viewModel = PaymentViewModel(
      reservationService,
      urlOpener,
      reservation: Reservation.fromJson(reservationJson()),
    );
    // Unless a test says otherwise, the payment page opens.
    when(urlOpener.open(any)).thenAnswer((_) async => true);
  });

  tearDown(() => viewModel.dispose());

  /// Makes the API answer [result] to asking for the checkout.
  void checkoutAnswers(Map<String, dynamic> result) {
    when(reservationService.createPayment(any)).thenAnswer((_) async => result);
  }

  /// Makes the API answer [reservation] when it is asked for by its id;
  /// `null` when the tourist has none.
  void reservationIs(Reservation? reservation) {
    when(
      reservationService.fetchOneOfMine(any),
    ).thenAnswer((_) async => reservation);
  }

  /// Makes asking for the reservation fail with [message].
  void reservationFails(String message) {
    when(
      reservationService.fetchOneOfMine(any),
    ).thenAnswer((_) async => throw Exception(message));
  }

  /// Leaves the ViewModel with the payment page already opened.
  Future<void> openThePaymentPage() async {
    checkoutAnswers(answered(checkoutJson()));
    await viewModel.pay();
  }

  test('starts with nothing asked for, and with the deadline of the '
      'reservation', () {
    expect(viewModel.stage, PaymentStage.idle);
    expect(viewModel.isPaying, isFalse);
    expect(viewModel.expiresAt, DateTime.utc(2027, 1, 10, 15, 30));
    verifyNever(reservationService.createPayment(any));
  });

  group('pay', () {
    test('asks for the payment and opens its page, once each, with the '
        'address exactly as the API sent it', () async {
      await openThePaymentPage();

      verify(reservationService.createPayment(reservationId)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(viewModel.stage, PaymentStage.opened);
      expect(viewModel.isPaying, isFalse);
      expect(viewModel.expiresAt, DateTime.utc(2027, 1, 10, 15, 45));
      // Having opened the page confirms nothing.
      expect(viewModel.isConfirmed, isFalse);
    });

    test('a second tap while it runs asks for nothing and opens nothing '
        'more', () async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) => answer.future);

      final first = viewModel.pay();
      expect(viewModel.isPaying, isTrue);
      final second = viewModel.pay();
      answer.complete(answered(checkoutJson()));
      await Future.wait([first, second]);

      verify(reservationService.createPayment(any)).called(1);
      verify(urlOpener.open(any)).called(1);
    });

    test('when the page does not open it says so, and trying again opens '
        'it', () async {
      when(urlOpener.open(any)).thenAnswer((_) async => false);
      await openThePaymentPage();

      expect(viewModel.stage, PaymentStage.notOpened);
      expect(viewModel.isPaying, isFalse);

      when(urlOpener.open(any)).thenAnswer((_) async => true);
      await viewModel.pay();

      expect(viewModel.stage, PaymentStage.opened);
      verify(urlOpener.open(checkoutUrl)).called(2);
    });

    test('goes back to the payment page once it was opened', () async {
      await openThePaymentPage();

      await viewModel.pay();

      verify(urlOpener.open(checkoutUrl)).called(2);
      expect(viewModel.stage, PaymentStage.opened);
    });

    test('when no answer arrives it opens nothing and can be tried '
        'again', () async {
      checkoutAnswers(rejected('No recibimos respuesta del servidor.'));
      await viewModel.pay();

      expect(viewModel.stage, PaymentStage.failed);
      expect(viewModel.errorMessage, 'No recibimos respuesta del servidor.');
      verifyNever(urlOpener.open(any));

      await openThePaymentPage();

      expect(viewModel.stage, PaymentStage.opened);
      verify(reservationService.createPayment(reservationId)).called(2);
    });

    test('an answer that cannot be read opens nothing', () async {
      checkoutAnswers({'success': true, 'data': null});

      await viewModel.pay();

      expect(viewModel.stage, PaymentStage.failed);
      expect(viewModel.errorMessage, isNotNull);
      verifyNever(urlOpener.open(any));
    });

    test('a 404 says the reservation is not the tourist\'s, with the '
        'message of the API, and is not asked for again', () async {
      checkoutAnswers(rejected('Reserva no encontrada.', statusCode: 404));

      await viewModel.pay();
      await viewModel.pay();

      expect(viewModel.stage, PaymentStage.notTheirs);
      expect(viewModel.errorMessage, 'Reserva no encontrada.');
      verify(reservationService.createPayment(any)).called(1);
      verifyNever(urlOpener.open(any));
    });

    test('opens nothing when the page was closed before the API '
        'answered', () async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) => answer.future);
      final closed = PaymentViewModel(
        reservationService,
        urlOpener,
        reservation: listedReservation('pending'),
      );

      final paying = closed.pay();
      closed.dispose();
      answer.complete(answered(checkoutJson()));
      await paying;

      verifyNever(urlOpener.open(any));
    });
  });

  group('a 409 when paying', () {
    const message = 'La reserva ya no admite pagos.';

    setUp(() => checkoutAnswers(rejected(message, statusCode: 409)));

    for (final status in ['confirmed', 'expired']) {
      test('of a reservation that is already $status shows that state, and '
          'no error', () async {
        reservationIs(listedReservation(status));

        await viewModel.pay();

        expect(viewModel.stage, PaymentStage.settled);
        expect(viewModel.reservation.status, status);
        expect(viewModel.isConfirmed, status == 'confirmed');
        expect(viewModel.errorMessage, isNull);
        verify(reservationService.fetchOneOfMine(reservationId)).called(1);
        verifyNever(urlOpener.open(any));
      });
    }

    test('of a reservation that is still pending says what the API said, and '
        'is not asked for again', () async {
      reservationIs(listedReservation('pending'));

      await viewModel.pay();
      await viewModel.pay();

      expect(viewModel.stage, PaymentStage.notPayable);
      expect(viewModel.errorMessage, message);
      verify(reservationService.createPayment(any)).called(1);
      verifyNever(urlOpener.open(any));
    });

    test('of a reservation that cannot be read says what the API said of the '
        'payment', () async {
      reservationFails('Sin respuesta.');

      await viewModel.pay();

      expect(viewModel.stage, PaymentStage.notPayable);
      expect(viewModel.errorMessage, message);
    });
  });

  group('coming back with a transaction', () {
    const transaction = '1234-1610641025-49201';

    /// The payment of [reservation] when the tourist comes back to it with
    /// [transaction].
    PaymentViewModel backTo(Reservation reservation) {
      final back = PaymentViewModel(
        reservationService,
        urlOpener,
        reservation: reservation,
        returnedTransactionId: transaction,
      );
      addTearDown(back.dispose);
      return back;
    }

    for (final status in ['confirmed', 'cancelled', 'expired']) {
      test('to a reservation that is $status tells that state, also when the '
          'transaction was not approved', () {
        final back = backTo(
          listedReservation(status, unapproved: [transaction]),
        );

        expect(back.stage, PaymentStage.settled);
        expect(back.isConfirmed, status == 'confirmed');
      });
    }

    test('that the API gives as not approved says so', () {
      final back = backTo(
        listedReservation('pending', unapproved: [null, transaction]),
      );

      expect(back.stage, PaymentStage.notApproved);
    });

    test('the API does not know is being confirmed, also when another one '
        'was not approved', () {
      final back = backTo(
        listedReservation('pending', unapproved: ['1234-1-1', null]),
      );

      expect(back.stage, PaymentStage.confirming);
    });

    test('that turns out not to be approved is told when it is asked '
        'about', () async {
      final back = backTo(listedReservation('pending'));
      reservationIs(listedReservation('pending', unapproved: [transaction]));

      await back.refresh();

      expect(back.stage, PaymentStage.notApproved);
    });

    test('says nothing more of it once the reservation is paid '
        'again', () async {
      final old = listedReservation('pending', unapproved: [transaction]);
      final back = backTo(old);
      checkoutAnswers(answered(checkoutJson()));
      reservationIs(old);

      await back.pay();
      expect(back.stage, PaymentStage.opened);

      await back.refresh();
      expect(back.stage, PaymentStage.confirming);
    });
  });

  group('refresh', () {
    test('a reservation that is still pending leaves the payment being '
        'confirmed, and the payment page within reach', () async {
      await openThePaymentPage();
      reservationIs(listedReservation('pending'));

      await viewModel.refresh();

      expect(viewModel.stage, PaymentStage.confirming);
      expect(viewModel.isConfirmed, isFalse);
      expect(viewModel.isRefreshing, isFalse);

      await viewModel.pay();
      verify(urlOpener.open(checkoutUrl)).called(2);
    });

    test('without a transaction tells of an attempt that was not approved '
        'when the API lists a new one', () async {
      await openThePaymentPage();
      reservationIs(listedReservation('pending', unapproved: ['1234-1-1']));

      await viewModel.refresh();

      expect(viewModel.stage, PaymentStage.attemptNotApproved);
    });

    for (final status in ['confirmed', 'expired']) {
      test('a reservation the API gives as $status ends the wait with that '
          'state', () async {
        await openThePaymentPage();
        reservationIs(listedReservation(status));

        await viewModel.refresh();

        expect(viewModel.stage, PaymentStage.settled);
        expect(viewModel.reservation.status, status);
        expect(viewModel.isConfirmed, status == 'confirmed');
        verify(reservationService.fetchOneOfMine(reservationId)).called(1);
      });
    }

    test('when the API does not have the reservation nothing is guessed: '
        'the payment is still being confirmed', () async {
      await openThePaymentPage();
      reservationIs(null);

      await viewModel.refresh();

      expect(viewModel.stage, PaymentStage.confirming);
      expect(viewModel.refreshErrorMessage, isNull);
    });

    test('when the API fails it exposes the message, keeps the payment '
        'being confirmed and can be asked again', () async {
      await openThePaymentPage();
      reservationFails('No recibimos respuesta.');

      await viewModel.refresh();

      expect(viewModel.refreshErrorMessage, 'No recibimos respuesta.');
      expect(viewModel.stage, PaymentStage.confirming);
      expect(viewModel.isRefreshing, isFalse);

      reservationIs(listedReservation('confirmed'));
      await viewModel.refresh();

      expect(viewModel.refreshErrorMessage, isNull);
      expect(viewModel.isConfirmed, isTrue);
    });

    test('asks nothing before the payment page was opened', () async {
      await viewModel.refresh();

      verifyNever(reservationService.fetchOneOfMine(any));
      expect(viewModel.stage, PaymentStage.idle);
    });
  });

  group('without a transaction, a reservation with attempts that were not '
      'approved', () {
    /// The attempts it already has: one of them without an identifier.
    const old = ['1234-1-1', null];

    /// The payment of a reservation in the state [status] that has the
    /// [old] attempts when its page is opened.
    PaymentViewModel openedWithOldOnes([String status = 'pending']) {
      final opened = PaymentViewModel(
        reservationService,
        urlOpener,
        reservation: listedReservation(status, unapproved: old),
      );
      addTearDown(opened.dispose);
      return opened;
    }

    setUp(() => checkoutAnswers(answered(checkoutJson())));

    test('tells of them when it is opened, and has asked for nothing', () {
      final opened = openedWithOldOnes();

      expect(opened.stage, PaymentStage.attemptNotApproved);
      expect(opened.isBackWithTransaction, isFalse);
      verifyNever(reservationService.fetchOneOfMine(any));
    });

    for (final status in ['confirmed', 'cancelled', 'expired']) {
      test('says only that it is $status when it is not pending', () {
        expect(openedWithOldOnes(status).stage, PaymentStage.settled);
      });
    }

    test('pays again from there, opening the page once', () async {
      final opened = openedWithOldOnes();

      await opened.pay();

      expect(opened.stage, PaymentStage.opened);
      verify(reservationService.createPayment(reservationId)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
    });

    test('does not tell of the old ones to whoever comes back from paying, '
        'and keeps waiting', () async {
      final opened = openedWithOldOnes();
      reservationIs(listedReservation('pending', unapproved: old));

      await opened.pay();
      await opened.refresh();

      expect(opened.stage, PaymentStage.confirming);
      expect(opened.isBackWithTransaction, isFalse);
    });

    for (final (description, transactionId) in [
      ('with an identifier', '1234-2-2'),
      ('without an identifier', null),
    ]) {
      test('tells of a new one $description when coming back from '
          'paying', () async {
        final opened = openedWithOldOnes();
        await opened.pay();
        reservationIs(
          listedReservation('pending', unapproved: [transactionId, ...old]),
        );

        await opened.refresh();

        expect(opened.stage, PaymentStage.attemptNotApproved);
      });
    }

    test('becomes confirmed when asked about from there and the API says '
        'so', () async {
      final opened = openedWithOldOnes();
      reservationIs(listedReservation('confirmed', unapproved: old));

      await opened.refresh();

      expect(opened.stage, PaymentStage.settled);
      expect(opened.isConfirmed, isTrue);
    });

    test('says why when asking from there fails, and can be asked '
        'again', () async {
      final opened = openedWithOldOnes();
      reservationFails('No recibimos respuesta.');

      await opened.refresh();

      expect(opened.stage, PaymentStage.attemptNotApproved);
      expect(opened.refreshErrorMessage, 'No recibimos respuesta.');

      reservationIs(listedReservation('confirmed'));
      await opened.refresh();

      expect(opened.refreshErrorMessage, isNull);
      expect(opened.isConfirmed, isTrue);
    });

    test('an answer that arrives while the payment is asked for moves '
        'nothing, and what it brought is not new later', () async {
      await viewModel.pay();
      final question = Completer<Reservation?>();
      final checkout = Completer<Map<String, dynamic>>();
      when(
        reservationService.fetchOneOfMine(any),
      ).thenAnswer((_) => question.future);
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) => checkout.future);
      final refreshing = viewModel.refresh();
      final paying = viewModel.pay();

      question.complete(listedReservation('pending', unapproved: old));
      await refreshing;
      expect(viewModel.stage, PaymentStage.confirming);

      checkout.complete(answered(checkoutJson()));
      await paying;
      reservationIs(listedReservation('pending', unapproved: old));
      await viewModel.refresh();
      expect(viewModel.stage, PaymentStage.confirming);
    });
  });

  test('there is a payment to confirm only for the transaction the person '
      'came back with, not after paying again without one', () async {
    final back = PaymentViewModel(
      reservationService,
      urlOpener,
      reservation: listedReservation('pending'),
      returnedTransactionId: '1234-1-1',
    );
    addTearDown(back.dispose);
    expect(back.stage, PaymentStage.confirming);
    expect(back.isBackWithTransaction, isTrue);
    checkoutAnswers(answered(checkoutJson()));
    reservationIs(listedReservation('pending'));

    await back.pay();
    await back.refresh();

    expect(back.stage, PaymentStage.confirming);
    expect(back.isBackWithTransaction, isFalse);
  });

  // The real ReservationService and the real HTTP client run here: the
  // network is the only thing doubled, because only the wire tells a new
  // attempt (201) from one that already existed (200).
  group('over the real service', () {
    late MockClient network;

    setUpAll(() {
      dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
    });

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      network = MockClient();
    });

    for (final statusCode in [201, 200]) {
      test('a checkout answered with $statusCode opens the payment page, '
          'with the same deadline and address', () async {
        when(
          network.post(
            any,
            headers: anyNamed('headers'),
            body: anyNamed('body'),
            encoding: anyNamed('encoding'),
          ),
        ).thenAnswer((_) async => jsonAnswer(statusCode, checkoutJson()));
        final overTheWire = PaymentViewModel(
          ReservationService(),
          urlOpener,
          reservation: Reservation.fromJson(reservationJson()),
        );
        addTearDown(overTheWire.dispose);

        await http.runWithClient(overTheWire.pay, () => network);

        expect(overTheWire.stage, PaymentStage.opened);
        expect(overTheWire.expiresAt, DateTime.utc(2027, 1, 10, 15, 45));
        verify(urlOpener.open(checkoutUrl)).called(1);
      });
    }
  });
}
