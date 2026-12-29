import 'dart:async';

import 'package:ecotur_app/models/reservation_model.dart';
import 'package:ecotur_app/view_models/my_reservations_viewmodel.dart';
import 'package:ecotur_app/view_models/payment_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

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
