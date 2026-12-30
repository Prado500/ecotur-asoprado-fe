import 'dart:async';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/services/reservation_service.dart';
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
    show answered, checkoutJson, reservationJson;
import 'models_test.dart' show paymentJson;
import 'payment_viewmodel_test.dart' show listedReservation;
import 'ui_render_test.mocks.dart';

/// The reservation of [reservationJson] as the API gives it when it is asked
/// for by its id: in the state [status] and with [payments].
Map<String, dynamic> ownReservationJson(
  String status, {
  List<Map<String, dynamic>> payments = const [],
}) => {
  ...reservationJson(),
  'status': status,
  'service_name': 'Paquete 8',
  'created_at': '2027-01-10T15:00:00Z',
  'payments': payments,
};

void main() {
  /// The id of the reservation the page is about.
  const reservationId = 77;

  late MockReservationService reservationService;
  late MockUrlOpenerService urlOpener;
  late ReservationDetailViewModel viewModel;

  setUp(() {
    reservationService = MockReservationService();
    urlOpener = MockUrlOpenerService();
    viewModel = ReservationDetailViewModel(
      reservationService,
      urlOpener,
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
    /// Pays the reservation from its page, and leaves the API answering that
    /// it is confirmed.
    Future<void> payIt() async {
      when(
        reservationService.createPayment(any),
      ).thenAnswer((_) async => answered(checkoutJson()));
      when(urlOpener.open(any)).thenAnswer((_) async => true);
      when(
        reservationService.fetchMine(
          group: anyNamed('group'),
          limit: anyNamed('limit'),
        ),
      ).thenAnswer((_) async => [listedReservation('confirmed')]);
      await viewModel.payment?.requestCheckout();
      await viewModel.payment?.openCheckout();
    }

    test('can be paid, with nothing asked for yet', () async {
      apiHas(ownReservationJson('pending'));

      await viewModel.load();

      expect(viewModel.payment?.stage, PaymentStage.idle);
      expect(viewModel.payment?.reservation.id, reservationId);
      verifyNever(reservationService.createPayment(any));
    });

    test('once the API says it is confirmed shows it so, with the payment '
        'that confirmed it', () async {
      apiHas(ownReservationJson('pending'));
      await viewModel.load();
      await payIt();
      apiHas(ownReservationJson('confirmed', payments: [paymentJson()]));

      await viewModel.payment?.refresh();
      await pumpEventQueue();

      expect(viewModel.reservation?.status, 'confirmed');
      expect(viewModel.payments.single.reference, 'R-41-1');
      verify(reservationService.fetchOneOfMine(reservationId)).called(2);
    });

    test('is still shown as confirmed when its payments cannot be asked '
        'for', () async {
      apiHas(ownReservationJson('pending'));
      await viewModel.load();
      await payIt();
      when(
        reservationService.fetchOneOfMine(any),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));

      await viewModel.payment?.refresh();
      await pumpEventQueue();

      expect(viewModel.reservation?.status, 'confirmed');
      expect(viewModel.payments, isEmpty);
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
      SharedPreferences.setMockInitialValues({});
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
