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
import 'ui_render_test.mocks.dart';

/// The reservation of [reservationJson] as the tourist's own list gives it,
/// in the state [status].
Reservation listedReservation(String status, {int id = 77}) =>
    Reservation.fromJson({
      ...reservationJson(id: id),
      'status': status,
      'service_name': 'Paquete 8',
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

  /// Makes the API list [rows] in the group [group] of the tourist's
  /// reservations, and nothing in the others.
  void listHas(String group, List<Reservation> rows) {
    when(
      reservationService.fetchMine(
        group: anyNamed('group'),
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
      ),
    ).thenAnswer(
      (invocation) async =>
          invocation.namedArguments[#group] == group ? rows : [],
    );
  }

  /// Leaves the ViewModel with the payment page already opened.
  Future<void> openThePaymentPage() async {
    checkoutAnswers(answered(checkoutJson()));
    await viewModel.requestCheckout();
    await viewModel.openCheckout();
  }

  test('starts with nothing asked for', () {
    expect(viewModel.stage, PaymentStage.idle);
    expect(viewModel.checkoutUrl, isNull);
    verifyNever(reservationService.createPayment(any));
  });

  group('requestCheckout', () {
    test('exposes the amount, the deadline and the address of the payment '
        'page exactly as the API sent it, and opens nothing', () async {
      checkoutAnswers(answered(checkoutJson()));

      await viewModel.requestCheckout();

      expect(viewModel.stage, PaymentStage.ready);
      expect(viewModel.amount, 85000);
      expect(viewModel.expiresAt, DateTime.utc(2027, 1, 10, 15, 45));
      expect(viewModel.checkoutUrl, checkoutUrl);
      expect(viewModel.errorMessage, isNull);
      verify(reservationService.createPayment(reservationId)).called(1);
      verifyNever(urlOpener.open(any));
    });

    test('a 409 says the reservation cannot be paid any more, with the '
        'message of the API, and leaves nothing to open', () async {
      checkoutAnswers(
        rejected('La reserva ya no admite pagos.', statusCode: 409),
      );

      await viewModel.requestCheckout();

      expect(viewModel.stage, PaymentStage.notPayable);
      expect(viewModel.errorMessage, 'La reserva ya no admite pagos.');
      expect(viewModel.checkoutUrl, isNull);
    });

    test('a 404 says the reservation is not the tourist\'s, with the '
        'message of the API', () async {
      checkoutAnswers(rejected('Reserva no encontrada.', statusCode: 404));

      await viewModel.requestCheckout();

      expect(viewModel.stage, PaymentStage.notTheirs);
      expect(viewModel.errorMessage, 'Reserva no encontrada.');
      expect(viewModel.checkoutUrl, isNull);
    });

    test('an answer the API will not change is not asked for again', () async {
      checkoutAnswers(
        rejected('La reserva ya no admite pagos.', statusCode: 409),
      );
      await viewModel.requestCheckout();

      await viewModel.requestCheckout();

      verify(reservationService.createPayment(any)).called(1);
    });

    test('when no answer arrives it can be asked for again', () async {
      checkoutAnswers(rejected('No recibimos respuesta del servidor.'));
      await viewModel.requestCheckout();

      expect(viewModel.stage, PaymentStage.failed);
      expect(viewModel.errorMessage, 'No recibimos respuesta del servidor.');

      checkoutAnswers(answered(checkoutJson()));
      await viewModel.requestCheckout();

      expect(viewModel.stage, PaymentStage.ready);
      expect(viewModel.errorMessage, isNull);
      verify(reservationService.createPayment(reservationId)).called(2);
    });

    test('a second call while the request lasts does not ask again', () async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) => answer.future);

      final first = viewModel.requestCheckout();
      expect(viewModel.stage, PaymentStage.requesting);
      final second = viewModel.requestCheckout();
      answer.complete(answered(checkoutJson()));
      await Future.wait([first, second]);

      verify(reservationService.createPayment(any)).called(1);
    });
  });

  group('openCheckout', () {
    test('hands the address of the API over untouched and leaves the '
        'payment being confirmed', () async {
      await openThePaymentPage();

      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(viewModel.stage, PaymentStage.confirming);
      expect(viewModel.openFailed, isFalse);
      expect(viewModel.isConfirmed, isFalse);
    });

    test('when the page does not open it says so, stays ready and a second '
        'tap opens it', () async {
      checkoutAnswers(answered(checkoutJson()));
      await viewModel.requestCheckout();
      when(urlOpener.open(any)).thenAnswer((_) async => false);

      await viewModel.openCheckout();

      expect(viewModel.openFailed, isTrue);
      expect(viewModel.stage, PaymentStage.ready);

      when(urlOpener.open(any)).thenAnswer((_) async => true);
      await viewModel.openCheckout();

      expect(viewModel.openFailed, isFalse);
      expect(viewModel.stage, PaymentStage.confirming);
    });

    test('opens nothing while there is no checkout', () async {
      await viewModel.openCheckout();

      verifyNever(urlOpener.open(any));
      expect(viewModel.stage, PaymentStage.idle);
    });

    test('while the reservation is pending the payment page can be opened '
        'again', () async {
      await openThePaymentPage();

      await viewModel.openCheckout();

      verify(urlOpener.open(checkoutUrl)).called(2);
      expect(viewModel.stage, PaymentStage.confirming);
    });
  });

  group('refresh', () {
    test('a reservation that is still pending keeps the payment being '
        'confirmed', () async {
      await openThePaymentPage();
      listHas('upcoming', [listedReservation('pending')]);

      await viewModel.refresh();

      expect(viewModel.stage, PaymentStage.confirming);
      expect(viewModel.isConfirmed, isFalse);
      expect(viewModel.isRefreshing, isFalse);
    });

    test('a reservation the API gives as confirmed ends the wait as '
        'confirmed', () async {
      await openThePaymentPage();
      listHas('upcoming', [
        listedReservation('pending', id: 12),
        listedReservation('confirmed'),
      ]);

      await viewModel.refresh();

      expect(viewModel.stage, PaymentStage.settled);
      expect(viewModel.isConfirmed, isTrue);
      expect(viewModel.reservation.status, 'confirmed');
    });

    test('a reservation that is no longer among the upcoming ones is looked '
        'for in the other groups, and its state ends the wait without '
        'confirming it', () async {
      await openThePaymentPage();
      listHas('expired', [listedReservation('expired')]);

      await viewModel.refresh();

      expect(viewModel.stage, PaymentStage.settled);
      expect(viewModel.isConfirmed, isFalse);
      expect(viewModel.reservation.status, 'expired');
    });

    test('when the API does not list the reservation nothing is guessed: '
        'the payment is still being confirmed', () async {
      await openThePaymentPage();
      listHas('upcoming', [listedReservation('confirmed', id: 12)]);

      await viewModel.refresh();

      expect(viewModel.stage, PaymentStage.confirming);
      expect(viewModel.isConfirmed, isFalse);
      expect(viewModel.refreshErrorMessage, isNull);
    });

    test('when the API fails it exposes the message, keeps the payment '
        'being confirmed and can be asked again', () async {
      await openThePaymentPage();
      when(
        reservationService.fetchMine(
          group: anyNamed('group'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      ).thenAnswer((_) async => throw Exception('No recibimos respuesta.'));

      await viewModel.refresh();

      expect(viewModel.refreshErrorMessage, 'No recibimos respuesta.');
      expect(viewModel.stage, PaymentStage.confirming);
      expect(viewModel.isRefreshing, isFalse);

      listHas('upcoming', [listedReservation('confirmed')]);
      await viewModel.refresh();

      expect(viewModel.refreshErrorMessage, isNull);
      expect(viewModel.isConfirmed, isTrue);
    });

    test('asks nothing before the payment page was opened', () async {
      checkoutAnswers(answered(checkoutJson()));
      await viewModel.requestCheckout();

      await viewModel.refresh();

      verifyNever(
        reservationService.fetchMine(
          group: anyNamed('group'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      );
      expect(viewModel.stage, PaymentStage.ready);
    });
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
      test('a checkout answered with $statusCode is ready to open, with '
          'the same amount, deadline and address', () async {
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

        await http.runWithClient(overTheWire.requestCheckout, () => network);

        expect(overTheWire.stage, PaymentStage.ready);
        expect(overTheWire.amount, 85000);
        expect(overTheWire.expiresAt, DateTime.utc(2027, 1, 10, 15, 45));
        expect(overTheWire.checkoutUrl, checkoutUrl);
      });
    }
  });
}
