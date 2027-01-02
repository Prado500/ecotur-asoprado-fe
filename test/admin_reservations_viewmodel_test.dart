import 'dart:async';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/services/reservation_service.dart';
import 'package:ecotur_app/view_models/admin_reservations_viewmodel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart';
import 'catalog_service_test.dart' show jsonAnswer;
import 'models_test.dart' show adminReservationJson;
import 'ui_render_test.mocks.dart';

// The service is doubled; the ViewModel is the real one. What is checked is
// what it asks the API for and what it leaves for the page to paint. The
// tests that wait for the pause of the search run under the clock of
// testWidgets, which moves by itself: nothing waits in real time.

/// [count] reservations as the list of the administration gives them, with
/// ids that start at [firstId].
List<Reservation> adminRows(int count, {int firstId = 1}) => [
  for (var i = 0; i < count; i++)
    Reservation.fromJson(adminReservationJson(changes: {'id': firstId + i})),
];

/// A package to narrow the list by, on sale.
const choice = PackageChoice(
  id: 83,
  name: 'Ruta del arroz',
  isAvailable: true,
  isDeleted: false,
);

void main() {
  /// A full page: as many reservations as the page asks for at once.
  const fullPage = AdminReservationsViewModel.pageSize;

  late MockReservationService reservationService;
  late AdminReservationsViewModel viewModel;

  /// What the API was asked for the list with, in order: the query, and the
  /// offset under `offset`.
  late List<Map<String, String>> asked;

  /// Makes the API answer the list with what [answer] gives for its query.
  void apiAnswers(
    Future<List<Reservation>> Function(Map<String, String> query) answer,
  ) {
    when(
      reservationService.fetchAll(
        filters: anyNamed('filters'),
        limit: anyNamed('limit'),
        offset: anyNamed('offset'),
      ),
    ).thenAnswer((invocation) {
      final named = invocation.namedArguments;
      final query = {
        ...(named[#filters] as ReservationFilters).toQueryParameters(),
        'limit': '${named[#limit]}',
        'offset': '${named[#offset]}',
      };
      asked.add(query);
      return answer(query);
    });
  }

  setUp(() {
    asked = [];
    reservationService = MockReservationService();
    viewModel = AdminReservationsViewModel(reservationService);
    apiAnswers((_) async => adminRows(2));
    when(
      reservationService.fetchPackageChoices(),
    ).thenAnswer((_) async => [choice]);
  });

  tearDown(() => viewModel.dispose());

  group('the first page', () {
    test('asks for 20 of every reservation, the newest first, and for the '
        'packages', () async {
      await viewModel.refresh();

      expect(asked, [
        {'sort': 'newest', 'limit': '20', 'offset': '0'},
      ]);
      expect(viewModel.reservations, hasLength(2));
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.hasMore, isFalse);
      expect(viewModel.packages, [choice]);
    });

    test('that fails says why, and trying again brings it', () async {
      apiAnswers((_) async => throw Exception('Sin respuesta.'));
      await viewModel.load();
      expect(viewModel.errorMessage, 'Sin respuesta.');
      expect(viewModel.isLoading, isFalse);

      apiAnswers((_) async => adminRows(1));
      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservations, hasLength(1));
    });

    test('works without the packages when they do not arrive, and asks for '
        'them again the next time', () async {
      when(
        reservationService.fetchPackageChoices(),
      ).thenAnswer((_) async => throw Exception('Sin respuesta.'));

      await viewModel.refresh();

      expect(viewModel.packages, isEmpty);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.reservations, hasLength(2));

      when(
        reservationService.fetchPackageChoices(),
      ).thenAnswer((_) async => [choice]);
      await viewModel.refresh();
      await viewModel.refresh();

      expect(viewModel.packages, [choice]);
      // Twice in three times: once they are here they are not asked for again.
      verify(reservationService.fetchPackageChoices()).called(2);
    });
  });

  group('the group of the pending refunds', () {
    test('asks for its own state, and the one chosen among all does not '
        'travel until the person comes back', () async {
      await viewModel.load();
      await viewModel.selectStatus('confirmed');

      await viewModel.selectGroup(AdminReservationGroup.pendingRefunds);

      expect(asked.last['status'], 'refund_pending');
      expect(viewModel.canFilterByStatus, isFalse);
      expect(viewModel.isFiltered, isFalse);

      await viewModel.selectGroup(AdminReservationGroup.all);

      expect(asked.last['status'], 'confirmed');
      expect(viewModel.isFiltered, isTrue);
    });

    test('takes the package, the days and the order too', () async {
      await viewModel.selectGroup(AdminReservationGroup.pendingRefunds);
      await viewModel.selectPackage(83);
      await viewModel.selectDateFrom(DateTime(2027, 1, 5));
      await viewModel.selectSort('service_day');

      expect(asked.last, {
        'status': 'refund_pending',
        'service_id': '83',
        'date_from': '2027-01-05',
        'sort': 'service_day',
        'limit': '20',
        'offset': '0',
      });
      expect(viewModel.isFiltered, isTrue);
    });
  });

  group('the filters', () {
    testWidgets('combine, and are taken away all at once, with the text and '
        'the order', (tester) async {
      viewModel.search('ana');
      await viewModel.selectStatus('live');
      await viewModel.selectPackage(83);
      await viewModel.selectDateFrom(DateTime(2027, 1, 5));
      await viewModel.selectDateTo(DateTime(2027, 1, 31));
      await viewModel.selectSort('service_day');

      expect(asked.last, {
        'search': 'ana',
        'status': 'live',
        'service_id': '83',
        'date_from': '2027-01-05',
        'date_to': '2027-01-31',
        'sort': 'service_day',
        'limit': '20',
        'offset': '0',
      });
      final before = asked.length;

      await viewModel.clearFilters();

      expect(asked, hasLength(before + 1));
      expect(asked.last, {'sort': 'newest', 'limit': '20', 'offset': '0'});
      expect(viewModel.isFiltered, isFalse);
      expect(viewModel.canClearFilters, isFalse);
      expect(viewModel.status, isNull);
      expect(viewModel.packageId, isNull);
      expect(viewModel.dateFrom, isNull);
      expect(viewModel.dateTo, isNull);
    });

    test('never make a range that ends before it starts', () async {
      await viewModel.selectDateFrom(DateTime(2027, 1, 10));
      final before = asked.length;

      await viewModel.selectDateTo(DateTime(2027, 1, 9));

      expect(viewModel.dateTo, isNull);
      expect(asked, hasLength(before));
    });

    test('tell "none matches" from "there is none"', () async {
      apiAnswers((_) async => []);
      await viewModel.load();
      expect(viewModel.isFiltered, isFalse);

      // Another order narrows nothing, but it can be taken away.
      await viewModel.selectSort('service_day');
      expect(viewModel.isFiltered, isFalse);
      expect(viewModel.canClearFilters, isTrue);

      await viewModel.selectPackage(83);
      expect(viewModel.isFiltered, isTrue);
    });
  });

  group('the search', () {
    const pause = AdminReservationsViewModel.searchPause;
    const justBefore = Duration(milliseconds: 1);

    testWidgets('asks once, when the person stops typing', (tester) async {
      await viewModel.load();

      viewModel.search('a');
      await tester.pump(pause - justBefore);
      viewModel.search('an');
      await tester.pump(pause - justBefore);
      viewModel.search('ana ');
      await tester.pump(pause - justBefore);
      expect(asked, hasLength(1));

      await tester.pump(justBefore);

      expect(asked, hasLength(2));
      expect(asked.last['search'], 'ana');
      expect(viewModel.isFiltered, isTrue);
    });

    testWidgets('does not send a blank text', (tester) async {
      await viewModel.load();

      viewModel.search('   ');
      await tester.pump(pause);

      expect(asked, hasLength(1));
      expect(viewModel.canClearFilters, isFalse);
    });

    testWidgets('leaves the newest answer on show when an older one arrives '
        'after it', (tester) async {
      final slow = Completer<List<Reservation>>();
      apiAnswers(
        (query) async =>
            query['search'] == 'ana' ? slow.future : adminRows(1, firstId: 50),
      );
      viewModel.search('ana');
      await tester.pump(pause);
      viewModel.search('bruno');
      await tester.pump(pause);
      expect(viewModel.reservations.single.id, 50);

      slow.complete(adminRows(3));
      await tester.pump();

      expect(viewModel.reservations.single.id, 50);
      expect(viewModel.isLoading, isFalse);
    });

    testWidgets('that is still waiting goes with the choice that is made '
        'meanwhile, and is not asked for twice', (tester) async {
      viewModel.search('ana');
      await viewModel.selectStatus('pending');
      expect(asked.single['search'], 'ana');

      await tester.pump(pause);

      expect(asked, hasLength(1));
    });

    testWidgets('asks for nothing once the page is closed', (tester) async {
      final closed = AdminReservationsViewModel(reservationService)
        ..search('ana')
        ..dispose();

      await tester.pump(pause);

      expect(asked, isEmpty);
      expect(closed.reservations, isEmpty);
    });
  });

  group('the next page', () {
    test('starts at 20, and a reservation that came twice is shown '
        'once', () async {
      apiAnswers(
        (query) async => query['offset'] == '0'
            ? adminRows(fullPage)
            : adminRows(2, firstId: fullPage),
      );
      await viewModel.load();
      expect(viewModel.hasMore, isTrue);

      await viewModel.loadMore();

      expect(asked.last['offset'], '20');
      expect(viewModel.reservations, hasLength(fullPage + 1));
      expect(viewModel.hasMore, isFalse);
    });

    test('that fails keeps what was brought, and can be tried again', () async {
      apiAnswers(
        (query) async => query['offset'] == '0'
            ? adminRows(fullPage)
            : throw Exception('Sin respuesta.'),
      );
      await viewModel.load();

      await viewModel.loadMore();

      expect(viewModel.reservations, hasLength(fullPage));
      expect(viewModel.loadMoreErrorMessage, 'Sin respuesta.');
      expect(viewModel.errorMessage, isNull);

      apiAnswers((_) async => adminRows(1, firstId: 99));
      await viewModel.loadMore();

      expect(asked.last['offset'], '20');
      expect(viewModel.loadMoreErrorMessage, isNull);
      expect(viewModel.reservations.last.id, 99);
    });

    testWidgets('goes on with what the list was asked for, not with what is '
        'being typed', (tester) async {
      apiAnswers((_) async => adminRows(fullPage));
      await viewModel.load();

      viewModel.search('ana');
      await viewModel.loadMore();

      expect(asked.last['offset'], '20');
      expect(asked.last.containsKey('search'), isFalse);

      await tester.pump(AdminReservationsViewModel.searchPause);
      expect(asked.last['search'], 'ana');
      expect(asked.last['offset'], '0');
    });
  });

  // The real service and the real HTTP client run here: the network is the
  // only thing doubled, to read what goes out on the wire.
  test('goes out to the routes of the API, and reads the packages among its '
      'metrics', () async {
    dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
    SharedPreferences.setMockInitialValues({});
    final network = MockClient();
    final sent = <Uri>[];
    when(network.get(any, headers: anyNamed('headers'))).thenAnswer((
      invocation,
    ) async {
      final uri = invocation.positionalArguments.first as Uri;
      sent.add(uri);
      return uri.path == '/reservas/'
          ? jsonAnswer(200, [adminReservationJson()])
          : jsonAnswer(200, {
              'active_packages': 0,
              'packages': [
                {
                  'id': 2,
                  'name': 'Taller',
                  'is_available': false,
                  'deleted_at': '2026-12-20T15:00:00Z',
                },
              ],
            });
    });
    final overTheWire = AdminReservationsViewModel(ReservationService());
    addTearDown(overTheWire.dispose);

    await http.runWithClient(overTheWire.refresh, () => network);

    expect(
      sent.map((uri) => uri.path),
      unorderedEquals(['/reservas/', '/reservas/por-paquete']),
    );
    expect(overTheWire.reservations.single.email, 'ana@correo.com');
    final package = overTheWire.packages.single;
    expect(package.id, 2);
    expect(package.name, 'Taller');
    expect(package.isAvailable, isFalse);
    expect(package.isDeleted, isTrue);
  });
}
