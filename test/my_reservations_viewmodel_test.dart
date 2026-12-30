import 'dart:async';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/services/reservation_service.dart';
import 'package:ecotur_app/view_models/my_reservations_viewmodel.dart';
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

// The service that lists the reservations is doubled; the ViewModel is the
// real one. What is checked is what it asks the API for and what it leaves
// for the page to paint.

/// [count] reservations as the tourist's own list gives them, in the state
/// [status], with ids that start at [firstId].
List<Reservation> rows(
  int count, {
  String status = 'confirmed',
  int firstId = 1,
}) => [
  for (var i = 0; i < count; i++) listedReservation(status, id: firstId + i),
];

void main() {
  /// A full page: as many reservations as the page asks for at once.
  const fullPage = MyReservationsViewModel.pageSize;

  late MockReservationService reservationService;
  late MockUrlOpenerService urlOpener;
  late MyReservationsViewModel viewModel;

  setUp(() {
    reservationService = MockReservationService();
    urlOpener = MockUrlOpenerService();
    viewModel = MyReservationsViewModel(reservationService, urlOpener);
  });

  tearDown(() => viewModel.dispose());

  /// Makes the API answer every page asked for with what [answer] gives for
  /// its group and its offset.
  void apiAnswers(
    Future<List<Reservation>> Function(String? group, int? offset) answer,
  ) {
    when(
      reservationService.fetchMine(
        group: anyNamed('group'),
        status: anyNamed('status'),
        dateFrom: anyNamed('dateFrom'),
        dateTo: anyNamed('dateTo'),
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
      ),
    ).thenAnswer(
      (invocation) => answer(
        invocation.namedArguments[#group] as String?,
        invocation.namedArguments[#offset] as int?,
      ),
    );
  }

  /// Makes the API list [first] as the first page of any group and [next]
  /// as the page after it.
  void apiLists(List<Reservation> first, {List<Reservation> next = const []}) {
    apiAnswers((_, offset) async => offset == 0 ? first : next);
  }

  group('the first page', () {
    test('opens on the upcoming reservations and asks for 20 of them from '
        'the start', () async {
      final upcoming = rows(3);
      apiLists(upcoming);

      await viewModel.load();

      expect(viewModel.group, 'upcoming');
      expect(viewModel.reservations, upcoming);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      verify(
        reservationService.fetchMine(group: 'upcoming', limit: 20, offset: 0),
      ).called(1);
    });

    test('is loading, with nothing to show, until the API answers', () async {
      final answer = Completer<List<Reservation>>();
      apiAnswers((_, _) => answer.future);

      final loading = viewModel.load();

      expect(viewModel.isLoading, isTrue);
      expect(viewModel.reservations, isEmpty);

      answer.complete(rows(1));
      await loading;

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.reservations, hasLength(1));
    });

    test('of a group without reservations is empty, with no error and no '
        'more to bring', () async {
      apiLists(const []);

      await viewModel.load();

      expect(viewModel.reservations, isEmpty);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.hasMore, isFalse);
      expect(viewModel.isLoading, isFalse);
    });

    test('that fails says what the API said, and trying again brings the '
        'reservations', () async {
      apiAnswers((_, _) async => throw Exception('No pudimos cargar.'));

      await viewModel.load();

      expect(viewModel.errorMessage, 'No pudimos cargar.');
      expect(viewModel.reservations, isEmpty);
      expect(viewModel.isLoading, isFalse);

      apiLists(rows(2));
      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservations, hasLength(2));
    });
  });

  group('choosing a group', () {
    test(
      'asks for the first page of that group and shows it instead',
      () async {
        final cancelled = rows(2, status: 'cancelled', firstId: 50);
        apiAnswers(
          (group, _) async => group == 'cancelled' ? cancelled : rows(4),
        );
        await viewModel.load();

        await viewModel.selectGroup('cancelled');

        expect(viewModel.group, 'cancelled');
        expect(viewModel.reservations, cancelled);
        verify(
          reservationService.fetchMine(
            group: 'cancelled',
            limit: 20,
            offset: 0,
          ),
        ).called(1);
      },
    );

    test('that is already on show asks for nothing', () async {
      apiLists(rows(1));
      await viewModel.load();
      clearInteractions(reservationService);

      await viewModel.selectGroup('upcoming');

      verifyNever(
        reservationService.fetchMine(
          group: anyNamed('group'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      );
    });

    test('drops the answer of the group that was left when it arrives '
        'late', () async {
      final upcoming = Completer<List<Reservation>>();
      final past = rows(1, firstId: 90);
      apiAnswers(
        (group, _) =>
            group == 'upcoming' ? upcoming.future : Future.value(past),
      );
      final leftBehind = viewModel.load();

      await viewModel.selectGroup('past');
      upcoming.complete(rows(5));
      await leftBehind;

      expect(viewModel.group, 'past');
      expect(viewModel.reservations, past);
      expect(viewModel.isLoading, isFalse);
    });
  });

  group('the next page', () {
    test('is offered after a full one, asked for from where that one ended '
        'and added to it', () async {
      final first = rows(fullPage);
      final second = rows(3, firstId: 100);
      apiLists(first, next: second);
      await viewModel.load();

      expect(viewModel.hasMore, isTrue);

      await viewModel.loadMore();

      expect(viewModel.reservations, [...first, ...second]);
      expect(viewModel.isLoadingMore, isFalse);
      // The second page arrived short: it was the last one.
      expect(viewModel.hasMore, isFalse);
      verify(
        reservationService.fetchMine(group: 'upcoming', limit: 20, offset: 20),
      ).called(1);
    });

    test('is not offered after a short one, and asking for it calls '
        'nothing', () async {
      apiLists(rows(fullPage - 1));
      await viewModel.load();
      clearInteractions(reservationService);

      expect(viewModel.hasMore, isFalse);

      await viewModel.loadMore();

      verifyNever(
        reservationService.fetchMine(
          group: anyNamed('group'),
          limit: anyNamed('limit'),
          offset: anyNamed('offset'),
        ),
      );
    });

    test('that starts with the last reservation of the one before leaves it '
        'out, and is still followed by another', () async {
      final first = [
        ...rows(fullPage - 1),
        listedReservation('pending', id: fullPage),
      ];
      // One was booked meanwhile: every other one moved one place.
      final second = [
        listedReservation('pending', id: fullPage),
        ...rows(fullPage - 1, firstId: fullPage + 1),
      ];
      apiLists(first, next: second);
      await viewModel.load();
      final payment = viewModel.paymentOf(first.last);

      await viewModel.loadMore();

      expect(viewModel.reservations, hasLength(39));
      expect({for (final row in viewModel.reservations) row.id}, hasLength(39));
      expect(viewModel.hasMore, isTrue);
      expect(viewModel.paymentOf(first.last), same(payment));

      // The API counts the 40 it gave, not the 39 on show.
      await viewModel.loadMore();
      verify(
        reservationService.fetchMine(group: 'upcoming', limit: 20, offset: 40),
      ).called(1);
    });

    test('that arrives empty stops being offered and keeps what was '
        'brought', () async {
      final first = rows(fullPage);
      apiLists(first);
      await viewModel.load();

      await viewModel.loadMore();

      expect(viewModel.reservations, first);
      expect(viewModel.hasMore, isFalse);
      expect(viewModel.loadMoreErrorMessage, isNull);
    });

    test('that fails keeps what was brought, says why and can be asked for '
        'again', () async {
      final first = rows(fullPage);
      apiAnswers(
        (_, offset) async =>
            offset == 0 ? first : throw Exception('Sin respuesta.'),
      );
      await viewModel.load();

      await viewModel.loadMore();

      expect(viewModel.reservations, first);
      expect(viewModel.loadMoreErrorMessage, 'Sin respuesta.');
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isLoadingMore, isFalse);
      expect(viewModel.hasMore, isTrue);

      apiLists(first, next: rows(1, firstId: 100));
      await viewModel.loadMore();

      expect(viewModel.reservations, hasLength(fullPage + 1));
      expect(viewModel.loadMoreErrorMessage, isNull);
    });

    test('is asked for once when it is asked for again while it is on its '
        'way', () async {
      final second = Completer<List<Reservation>>();
      apiAnswers(
        (_, offset) =>
            offset == 0 ? Future.value(rows(fullPage)) : second.future,
      );
      await viewModel.load();

      final first = viewModel.loadMore();
      final again = viewModel.loadMore();

      expect(viewModel.isLoadingMore, isTrue);

      second.complete(rows(2, firstId: 100));
      await Future.wait([first, again]);

      expect(viewModel.reservations, hasLength(fullPage + 2));
      verify(
        reservationService.fetchMine(group: 'upcoming', limit: 20, offset: 20),
      ).called(1);
    });
  });

  group('the filters', () {
    final from = DateTime(2027, 1, 10);
    final to = DateTime(2027, 1, 20);

    /// Opens the group with every reservation and forgets what was asked
    /// for to get there.
    Future<void> openAll() async {
      await viewModel.selectGroup('all');
      clearInteractions(reservationService);
    }

    test('are only there in the group with every reservation', () async {
      apiLists(rows(1));
      await viewModel.load();

      for (final group in MyReservationsViewModel.groups) {
        await viewModel.selectGroup(group);
        expect(viewModel.canFilter, group == 'all', reason: group);
      }
    });

    test('none chosen, none travels', () async {
      apiLists(rows(1));

      await viewModel.selectGroup('all');

      expect(viewModel.isFiltered, isFalse);
      verify(
        reservationService.fetchMine(group: 'all', limit: 20, offset: 0),
      ).called(1);
    });

    test('travel with the group as they are chosen, each time from the first '
        'page', () async {
      apiLists(rows(1));
      await openAll();

      await viewModel.selectStatus('confirmed');
      await viewModel.selectDateFrom(from);
      await viewModel.selectDateTo(to);

      expect(viewModel.isFiltered, isTrue);
      verifyInOrder([
        reservationService.fetchMine(
          group: 'all',
          status: 'confirmed',
          limit: 20,
          offset: 0,
        ),
        reservationService.fetchMine(
          group: 'all',
          status: 'confirmed',
          dateFrom: from,
          limit: 20,
          offset: 0,
        ),
        reservationService.fetchMine(
          group: 'all',
          status: 'confirmed',
          dateFrom: from,
          dateTo: to,
          limit: 20,
          offset: 0,
        ),
      ]);
    });

    test('do not travel with another group, and are there when the person '
        'comes back', () async {
      apiLists(rows(1));
      await openAll();
      await viewModel.selectStatus('expired');

      await viewModel.selectGroup('past');

      expect(viewModel.isFiltered, isFalse);
      verify(
        reservationService.fetchMine(group: 'past', limit: 20, offset: 0),
      ).called(1);

      await viewModel.selectGroup('all');

      expect(viewModel.status, 'expired');
      verify(
        reservationService.fetchMine(
          group: 'all',
          status: 'expired',
          limit: 20,
          offset: 0,
        ),
      ).called(2);
    });

    test('are kept by the next page', () async {
      apiLists(rows(fullPage), next: rows(2, firstId: 100));
      await openAll();
      await viewModel.selectStatus('confirmed');
      await viewModel.selectDateFrom(from);

      await viewModel.loadMore();

      expect(viewModel.reservations, hasLength(fullPage + 2));
      verify(
        reservationService.fetchMine(
          group: 'all',
          status: 'confirmed',
          dateFrom: from,
          limit: 20,
          offset: 20,
        ),
      ).called(1);
    });

    test('taken away ask for every reservation again', () async {
      apiLists(rows(1));
      await openAll();
      await viewModel.selectStatus('confirmed');
      await viewModel.selectDateFrom(from);
      await viewModel.selectDateTo(to);

      await viewModel.clearFilters();

      expect(viewModel.isFiltered, isFalse);
      expect(viewModel.status, isNull);
      expect(viewModel.dateFrom, isNull);
      expect(viewModel.dateTo, isNull);
      verify(
        reservationService.fetchMine(group: 'all', limit: 20, offset: 0),
      ).called(1);
    });

    test('never leave a range that ends before it starts', () async {
      apiLists(rows(1));
      await openAll();
      await viewModel.selectDateFrom(from);
      clearInteractions(reservationService);
      final dayBefore = DateTime(2027, 1, 9);

      expect(viewModel.canEndOn(dayBefore), isFalse);
      // A range of one day is a range: both ends are included.
      expect(viewModel.canEndOn(from), isTrue);

      await viewModel.selectDateTo(dayBefore);

      expect(viewModel.dateTo, isNull);
      verifyZeroInteractions(reservationService);

      await viewModel.selectDateTo(to);
      final dayAfter = DateTime(2027, 1, 21);

      expect(viewModel.canStartOn(dayAfter), isFalse);
      expect(viewModel.canStartOn(to), isTrue);

      await viewModel.selectDateFrom(dayAfter);

      expect(viewModel.dateFrom, from);
    });

    test('that nothing matches leave an empty list that is told apart from '
        'having none', () async {
      apiLists([]);
      await openAll();

      expect(viewModel.reservations, isEmpty);
      expect(viewModel.isFiltered, isFalse);

      await viewModel.selectStatus('cancelled');

      expect(viewModel.reservations, isEmpty);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.isFiltered, isTrue);
    });

    test('are kept when the search fails, and trying again sends them '
        'again', () async {
      apiLists(rows(1));
      await openAll();
      apiAnswers((_, _) async => throw Exception('Sin respuesta.'));

      await viewModel.selectStatus('confirmed');

      expect(viewModel.errorMessage, 'Sin respuesta.');
      expect(viewModel.status, 'confirmed');

      apiLists(rows(2));
      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservations, hasLength(2));
      verify(
        reservationService.fetchMine(
          group: 'all',
          status: 'confirmed',
          limit: 20,
          offset: 0,
        ),
      ).called(2);
    });

    // The real service and the real HTTP client run here: the network is
    // the only thing doubled, to read what goes out on the wire.
    test('go out with the names of the API and the days as AAAA-MM-DD, and '
        'one that is not chosen does not go out', () async {
      dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
      SharedPreferences.setMockInitialValues({});
      final network = MockClient();
      final asked = <Uri>[];
      when(network.get(any, headers: anyNamed('headers'))).thenAnswer((
        invocation,
      ) async {
        asked.add(invocation.positionalArguments.first as Uri);
        return jsonAnswer(200, <Object>[]);
      });
      final overTheWire = MyReservationsViewModel(
        ReservationService(),
        urlOpener,
      );
      addTearDown(overTheWire.dispose);

      await http.runWithClient(() async {
        await overTheWire.selectGroup('all');
        await overTheWire.selectStatus('confirmed');
        await overTheWire.selectDateTo(DateTime(2027, 3, 5));
      }, () => network);

      expect(asked.last.path, '/reservas/mias');
      expect(asked.last.queryParameters, {
        'group': 'all',
        'status': 'confirmed',
        'date_to': '2027-03-05',
        'limit': '20',
        'offset': '0',
      });
    });
  });

  group('the payment of a reservation', () {
    test('is there, with nothing asked for, only for one that waits for '
        'it', () async {
      final pending = listedReservation('pending', id: 7);
      final confirmed = listedReservation('confirmed', id: 8);
      final expired = listedReservation('expired', id: 9);
      apiLists([pending, confirmed, expired]);

      await viewModel.load();

      final payment = viewModel.paymentOf(pending);
      expect(payment?.reservation.id, 7);
      expect(payment?.stage, PaymentStage.idle);
      expect(viewModel.paymentOf(confirmed), isNull);
      expect(viewModel.paymentOf(expired), isNull);
      verifyNever(reservationService.createPayment(any));
    });

    test('is also there for a pending reservation of a later page, and the '
        'one of an earlier page stays the same', () async {
      final first = [
        listedReservation('pending', id: 1),
        ...rows(fullPage - 1, firstId: 2),
      ];
      final later = listedReservation('pending', id: 100);
      apiLists(first, next: [later]);
      await viewModel.load();
      final paymentOfFirst = viewModel.paymentOf(first.first);

      await viewModel.loadMore();

      expect(viewModel.paymentOf(later)?.reservation.id, 100);
      expect(viewModel.paymentOf(first.first), same(paymentOfFirst));
    });
  });
}
