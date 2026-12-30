import 'dart:async';
import 'dart:convert';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/services/reservation_service.dart';
import 'package:ecotur_app/view_models/checkout_viewmodel.dart';
import 'package:ecotur_app/view_models/payment_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart';
import 'catalog_service_test.dart' show jsonAnswer;
import 'payment_viewmodel_test.dart' show listedReservation;
import 'ui_render_test.mocks.dart';

/// The address of the payment page of [checkoutJson], with what a real one
/// carries: a query, a colon in the name of a parameter and an encoded
/// character. The client must hand it over as it is.
const String checkoutUrl =
    'https://checkout.wompi.co/p/?public-key=pub_test_abc&currency=COP'
    '&amount-in-cents=8500000&reference=res-77-1'
    '&signature:integrity=3f2a%2Bb9';

/// What the HTTP client hands over when the API answered well with [data].
Map<String, dynamic> answered(Object data) => {'success': true, 'data': data};

/// What the HTTP client hands over when a request did not work: the
/// [message] and, when an answer arrived, its [statusCode]. Without one, no
/// answer arrived at all.
Map<String, dynamic> rejected(String message, {int? statusCode}) => {
  'success': false,
  'message': message,
  'statusCode': ?statusCode,
};

/// A reservation as `POST /reservas/` answers it.
Map<String, dynamic> reservationJson({int id = 77}) => {
  'id': id,
  'service_id': 8,
  'cedula': '1234567890',
  'reservation_date': '2027-01-15',
  'status': 'pending',
  'total_amount': '85000.00',
  'party_size_snapshot': 4,
  'expires_at': '2027-01-10T15:30:00Z',
};

/// A checkout as `POST /reservas/{id}/pagos` answers it.
Map<String, dynamic> checkoutJson() => {
  'reference': 'res-77-1',
  'status': 'pending',
  'amount': '85000.00',
  'expires_at': '2027-01-10T15:45:00Z',
  'checkout_url': checkoutUrl,
};

void main() {
  /// The package and the day the page is about.
  const packageId = 8;
  final day = DateTime(2027, 1, 15);

  /// The id of the reservation the API creates.
  const reservationId = 77;

  late MockReservationService reservationService;
  late MockUrlOpenerService urlOpener;
  late CheckoutViewModel viewModel;

  setUp(() {
    reservationService = MockReservationService();
    urlOpener = MockUrlOpenerService();
    viewModel = CheckoutViewModel(
      reservationService,
      urlOpener,
      serviceId: packageId,
      day: day,
    );
    // Unless a test says otherwise, the payment page opens.
    when(urlOpener.open(any)).thenAnswer((_) async => true);
  });

  tearDown(() => viewModel.dispose());

  /// Makes the API answer [result] to creating the reservation.
  void creatingAnswers(Map<String, dynamic> result) {
    when(
      reservationService.createReservation(any, any),
    ).thenAnswer((_) async => result);
  }

  /// Makes the API answer [result] to asking for the checkout.
  void checkoutAnswers(Map<String, dynamic> result) {
    when(reservationService.createPayment(any)).thenAnswer((_) async => result);
  }

  /// Makes the API list [unpaid] when the unpaid reservations of the
  /// tourist are asked for.
  void unpaidOnesAre(Future<List<Reservation>> Function() unpaid) {
    when(
      reservationService.fetchMine(group: 'all', status: 'pending'),
    ).thenAnswer((_) => unpaid());
  }

  group('confirm', () {
    test('creates the reservation of the package for the day, exposes it '
        'and stops confirming', () async {
      creatingAnswers(answered(reservationJson()));
      checkoutAnswers(answered(checkoutJson()));

      await viewModel.confirm();

      verify(reservationService.createReservation(packageId, day)).called(1);
      expect(viewModel.reservation?.id, reservationId);
      expect(viewModel.reservation?.totalAmount, 85000);
      expect(viewModel.isConfirming, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.needsAnotherDate, isFalse);
    });

    test('a 409 exposes the message of the API and leaves no reservation, '
        'and the same day can be tried again', () async {
      creatingAnswers(
        rejected('Ya tienes una reserva para esa fecha.', statusCode: 409),
      );
      unpaidOnesAre(() async => []);

      await viewModel.confirm();

      expect(viewModel.errorMessage, 'Ya tienes una reserva para esa fecha.');
      expect(viewModel.reservation, isNull);
      expect(viewModel.payment, isNull);
      expect(viewModel.needsAnotherDate, isFalse);
      expect(viewModel.isConfirming, isFalse);
    });

    for (final statusCode in [400, 422]) {
      test('a $statusCode exposes the message of the API and asks for '
          'another day', () async {
        creatingAnswers(
          rejected('La fecha no está disponible.', statusCode: statusCode),
        );

        await viewModel.confirm();

        expect(viewModel.errorMessage, 'La fecha no está disponible.');
        expect(viewModel.needsAnotherDate, isTrue);
        expect(viewModel.reservation, isNull);
        expect(viewModel.isConfirming, isFalse);
        // The way out is another day: no other reservation is looked for.
        expect(viewModel.unpaidReservation, isNull);
        verifyNever(
          reservationService.fetchMine(
            group: anyNamed('group'),
            status: anyNamed('status'),
          ),
        );
      });
    }

    test('when no answer arrives it exposes the message and trying again '
        'creates the reservation', () async {
      creatingAnswers(rejected('No recibimos respuesta del servidor.'));
      await viewModel.confirm();

      expect(viewModel.errorMessage, 'No recibimos respuesta del servidor.');
      expect(viewModel.needsAnotherDate, isFalse);
      expect(viewModel.reservation, isNull);

      creatingAnswers(answered(reservationJson()));
      checkoutAnswers(answered(checkoutJson()));
      await viewModel.confirm();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservation?.id, reservationId);
      verify(reservationService.createReservation(packageId, day)).called(2);
    });

    test('an answer without the fields of a reservation is told as '
        'unreadable, and nothing is asked for after it', () async {
      creatingAnswers(answered({'id': reservationId}));

      await viewModel.confirm();

      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.reservation, isNull);
      expect(viewModel.isConfirming, isFalse);
      verifyNever(reservationService.createPayment(any));
    });

    test('a second tap while the request lasts does not create another '
        'reservation', () async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservationService.createReservation(any, any),
      ).thenAnswer((_) => answer.future);
      checkoutAnswers(answered(checkoutJson()));

      final firstTap = viewModel.confirm();
      expect(viewModel.isConfirming, isTrue);
      final secondTap = viewModel.confirm();
      answer.complete(answered(reservationJson()));
      await Future.wait([firstTap, secondTap]);

      verify(reservationService.createReservation(any, any)).called(1);
    });

    test('once the reservation exists, another tap creates nothing', () async {
      creatingAnswers(answered(reservationJson()));
      checkoutAnswers(answered(checkoutJson()));
      await viewModel.confirm();

      await viewModel.confirm();

      verify(reservationService.createReservation(any, any)).called(1);
      verify(reservationService.createPayment(any)).called(1);
    });
  });

  // The API answers 409 for several reasons and tells none apart. Only an
  // unpaid reservation changes what the page offers.
  group('after a 409', () {
    const message = 'Tienes una reserva pendiente de pago.';

    setUp(() => creatingAnswers(rejected(message, statusCode: 409)));

    test('with an unpaid reservation it exposes that one next to the message '
        'of the API', () async {
      unpaidOnesAre(() async => [listedReservation('pending', id: 41)]);

      await viewModel.confirm();

      expect(viewModel.unpaidReservation?.id, 41);
      expect(viewModel.errorMessage, message);
      expect(viewModel.reservation, isNull);
      expect(viewModel.isConfirming, isFalse);
    });

    test('without an unpaid reservation it exposes none, and the message '
        'stays', () async {
      unpaidOnesAre(() async => []);

      await viewModel.confirm();

      expect(viewModel.unpaidReservation, isNull);
      expect(viewModel.errorMessage, message);
      expect(viewModel.needsAnotherDate, isFalse);
      expect(viewModel.isConfirming, isFalse);
    });

    test('when the unpaid ones cannot be asked for it exposes none, and the '
        'message of the booking stays', () async {
      unpaidOnesAre(() async => throw Exception('Sin respuesta.'));

      await viewModel.confirm();

      expect(viewModel.unpaidReservation, isNull);
      expect(viewModel.errorMessage, message);
      expect(viewModel.isConfirming, isFalse);
    });

    test('it is still confirming until the unpaid ones are known', () async {
      final unpaid = Completer<List<Reservation>>();
      unpaidOnesAre(() => unpaid.future);

      final confirming = viewModel.confirm();
      await untilCalled(
        reservationService.fetchMine(group: 'all', status: 'pending'),
      );

      expect(viewModel.isConfirming, isTrue);

      unpaid.complete([]);
      await confirming;

      expect(viewModel.isConfirming, isFalse);
    });
  });

  // One tap creates the reservation, asks for its payment and opens the
  // payment page.
  group('the only tap', () {
    test('creates the reservation, asks for its payment and opens the '
        'payment page, once each', () async {
      creatingAnswers(answered(reservationJson()));
      checkoutAnswers(answered(checkoutJson()));

      await viewModel.confirm();

      verify(reservationService.createReservation(packageId, day)).called(1);
      verify(reservationService.createPayment(reservationId)).called(1);
      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(viewModel.payment?.stage, PaymentStage.opened);
    });

    test('is still confirming, with nothing to show, until the payment page '
        'is open', () async {
      final checkout = Completer<Map<String, dynamic>>();
      final opening = Completer<bool>();
      creatingAnswers(answered(reservationJson()));
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) => checkout.future);
      when(urlOpener.open(any)).thenAnswer((_) => opening.future);
      // What the page could paint each time it is told.
      final shown = <(bool, Reservation?)>[];
      viewModel.addListener(
        () => shown.add((viewModel.isConfirming, viewModel.reservation)),
      );

      final confirming = viewModel.confirm();
      await untilCalled(reservationService.createPayment(any));
      expect(viewModel.isConfirming, isTrue);
      expect(viewModel.payment, isNull);

      checkout.complete(answered(checkoutJson()));
      await untilCalled(urlOpener.open(any));
      expect(viewModel.isConfirming, isTrue);
      expect(viewModel.reservation, isNull);

      opening.complete(true);
      await confirming;

      expect(viewModel.isConfirming, isFalse);
      expect(viewModel.reservation?.id, reservationId);
      // The page changes once: from confirming to the reservation.
      expect(shown, [(true, null), (false, viewModel.reservation)]);
    });

    test('when creating the reservation fails asks for no payment and opens '
        'nothing', () async {
      creatingAnswers(
        rejected('Ya tienes una reserva para esa fecha.', statusCode: 409),
      );
      unpaidOnesAre(() async => []);

      await viewModel.confirm();

      verifyNever(reservationService.createPayment(any));
      verifyNever(urlOpener.open(any));
    });

    test('when asking for the payment fails the reservation stays exposed, '
        'and trying again asks for the payment and creates no other '
        'reservation', () async {
      creatingAnswers(answered(reservationJson()));
      checkoutAnswers(rejected('No recibimos respuesta del servidor.'));

      await viewModel.confirm();

      expect(viewModel.reservation?.id, reservationId);
      expect(viewModel.isConfirming, isFalse);
      expect(viewModel.payment?.stage, PaymentStage.failed);
      expect(
        viewModel.payment?.errorMessage,
        'No recibimos respuesta del servidor.',
      );
      verifyNever(urlOpener.open(any));

      checkoutAnswers(answered(checkoutJson()));
      await viewModel.payment?.pay();

      expect(viewModel.payment?.stage, PaymentStage.opened);
      verify(reservationService.createPayment(reservationId)).called(2);
      verify(reservationService.createReservation(any, any)).called(1);
    });

    test('takes nobody to pay when the page was closed before the '
        'reservation was created', () async {
      final answer = Completer<Map<String, dynamic>>();
      when(
        reservationService.createReservation(any, any),
      ).thenAnswer((_) => answer.future);
      final closed = CheckoutViewModel(
        reservationService,
        urlOpener,
        serviceId: packageId,
        day: day,
      );

      final confirming = closed.confirm();
      closed.dispose();
      answer.complete(answered(reservationJson()));
      await confirming;

      verifyNever(reservationService.createPayment(any));
      verifyNever(urlOpener.open(any));
    });

    test('tells its listeners what happens to the payment', () async {
      creatingAnswers(answered(reservationJson()));
      checkoutAnswers(rejected('No recibimos respuesta del servidor.'));
      await viewModel.confirm();
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      checkoutAnswers(answered(checkoutJson()));
      await viewModel.payment?.pay();

      // Once when it starts and once when the page is open.
      expect(notifications, 2);
    });
  });

  // The real ReservationService and the real HTTP client run here: the
  // network is the only thing doubled, to read what goes out on the wire.
  group('over the real service', () {
    late MockClient network;

    setUpAll(() {
      dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
    });

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      network = MockClient();
    });

    test('creating sends the id of the package and the day as '
        'AAAA-MM-DD, and the checkout is asked for at the route of the new '
        'reservation', () async {
      final sent = <(Uri, Object?)>[];
      when(
        network.post(
          any,
          headers: anyNamed('headers'),
          body: anyNamed('body'),
          encoding: anyNamed('encoding'),
        ),
      ).thenAnswer((invocation) async {
        final uri = invocation.positionalArguments.first as Uri;
        sent.add((uri, json.decode(invocation.namedArguments[#body])));
        return uri.path.endsWith('/pagos')
            ? jsonAnswer(201, checkoutJson())
            : jsonAnswer(201, reservationJson());
      });
      final overTheWire = CheckoutViewModel(
        ReservationService(),
        urlOpener,
        serviceId: packageId,
        // A day and a month of one digit: the API takes them with zeros.
        day: DateTime(2027, 3, 5),
      );
      addTearDown(overTheWire.dispose);

      await http.runWithClient(overTheWire.confirm, () => network);

      expect(sent, hasLength(2));
      expect(sent[0].$1.path, '/reservas/');
      expect(sent[0].$2, {
        'service_id': packageId,
        'reservation_date': '2027-03-05',
      });
      expect(sent[1].$1.path, '/reservas/$reservationId/pagos');
      verify(urlOpener.open(checkoutUrl)).called(1);
      expect(overTheWire.payment?.stage, PaymentStage.opened);
    });
  });
}
