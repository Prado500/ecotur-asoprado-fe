import 'dart:async';
import 'dart:convert';

import 'package:ecotur_app/services/catalog_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client_test.mocks.dart';

/// Where the API lists the packages.
const String catalogPath = '/servicios/';

/// Where the API lists the days on which the package [id] can be booked.
String availabilityPath(int id) => '/servicios/$id/disponibilidad';

/// An answer of the API with [body] as JSON, in UTF-8 as the API sends it.
http.Response jsonAnswer(int statusCode, Object body) => http.Response.bytes(
  utf8.encode(json.encode(body)),
  statusCode,
  headers: {'content-type': 'application/json'},
);

/// A package as `GET /servicios/` sends it, with [photoCount] photos.
Map<String, Object?> packageJson(int id, {int photoCount = 5}) => {
  'id': id,
  'name': 'Paquete $id',
  'description': 'Un día en el embalse.',
  'category': 'agroturismo',
  'base_price': '85000.00',
  'party_size': 4,
  'is_available': true,
  'availability_mode': 'always',
  'availability_windows': <Object>[],
  'min_lead_days': 1,
  'images': [
    for (var number = 1; number <= photoCount; number++)
      {
        'id': id * 100 + number,
        'image_url': 'https://fotos.test/$id-$number.jpg',
        'is_primary': number == 1,
      },
  ],
};

/// The doubled network of a test: it keeps every GET it is asked for and
/// answers none until the test says so, as a real network takes its time.
///
/// The real services and the real HTTP client run over it; the double is
/// the generated one.
class HeldNetwork {
  /// Holds every GET that goes out through a new double of the network.
  HeldNetwork() {
    when(_client.get(any, headers: anyNamed('headers'))).thenAnswer((
      invocation,
    ) {
      final request = _HeldRequest(invocation.positionalArguments.first as Uri);
      _requests.add(request);
      return request.answer.future;
    });
  }

  final MockClient _client = MockClient();
  final List<_HeldRequest> _requests = [];

  /// Runs [body] with this network in place of the real one.
  Future<T> run<T>(Future<T> Function() body) =>
      http.runWithClient(body, () => _client);

  /// How many GETs went out to [path], answered or not. With [query], only
  /// those that carried exactly those parameters.
  int requestsTo(String path, {Map<String, String>? query}) => _requests
      .where(
        (request) =>
            request.uri.path == path &&
            (query == null ||
                _sameParameters(request.uri.queryParameters, query)),
      )
      .length;

  /// Answers with [response] every GET to [path] that is still waiting.
  /// There must be one: answering what nobody asked hides a mistake.
  void answer(String path, http.Response response) {
    final waiting = _requests.where(
      (request) => request.uri.path == path && !request.answer.isCompleted,
    );
    if (waiting.isEmpty) throw StateError('Nobody is waiting for $path');
    for (final request in waiting.toList()) {
      request.answer.complete(response);
    }
  }
}

/// Whether [a] and [b] hold the same parameters.
bool _sameParameters(Map<String, String> a, Map<String, String> b) =>
    a.length == b.length &&
    a.entries.every((entry) => b[entry.key] == entry.value);

class _HeldRequest {
  _HeldRequest(this.uri);

  final Uri uri;
  final Completer<http.Response> answer = Completer<http.Response>();
}

// The network is the only thing doubled here: the real CatalogService and
// the real ApiClient run against it.
void main() {
  late HeldNetwork network;

  /// The range the days are asked about, and another one.
  final from = DateTime(2027, 1, 1);
  final to = DateTime(2027, 12, 31);
  final earlierEnd = DateTime(2027, 6, 30);

  setUpAll(() {
    dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    network = HeldNetwork();
  });

  /// Lets the requests that were made reach the network.
  Future<void> requestsGoOut() => pumpEventQueue();

  group('a CatalogService that shares requests in flight', () {
    test('sends one request for two calls made before the first is '
        'answered, and both get the packages', () async {
      final service = CatalogService(sharesRequestsInFlight: true);

      final first = network.run(service.fetchServices);
      final second = network.run(service.fetchServices);
      await requestsGoOut();
      expect(network.requestsTo(catalogPath), 1);

      network.answer(catalogPath, jsonAnswer(200, [packageJson(8)]));

      expect((await first).single.id, 8);
      expect((await second).single.id, 8);
      expect(network.requestsTo(catalogPath), 1);
    });

    test('asks the API again for a call made after the answer: it keeps no '
        'answer', () async {
      final service = CatalogService(sharesRequestsInFlight: true);
      final first = network.run(service.fetchServices);
      await requestsGoOut();
      network.answer(catalogPath, jsonAnswer(200, [packageJson(8)]));
      await first;

      final later = network.run(service.fetchServices);
      await requestsGoOut();
      expect(network.requestsTo(catalogPath), 2);

      // The catalog changed meanwhile: the later call sees the new one.
      network.answer(catalogPath, jsonAnswer(200, <Object>[]));
      expect(await later, isEmpty);
    });

    test('gives the failure of a shared request to both calls, and asks '
        'again on the next one', () async {
      final service = CatalogService(sharesRequestsInFlight: true);
      final first = network.run(service.fetchServices);
      final second = network.run(service.fetchServices);
      final firstFails = expectLater(first, throwsException);
      final secondFails = expectLater(second, throwsException);
      await requestsGoOut();

      network.answer(
        catalogPath,
        jsonAnswer(500, {'detail': 'Error interno del servidor.'}),
      );
      await firstFails;
      await secondFails;
      expect(network.requestsTo(catalogPath), 1);

      final retry = network.run(service.fetchServices);
      await requestsGoOut();
      expect(network.requestsTo(catalogPath), 2);
      network.answer(catalogPath, jsonAnswer(200, [packageJson(8)]));
      expect((await retry).single.id, 8);
    });

    test('sends one request for the days of the same package and range, '
        'and another for another package or another range', () async {
      final service = CatalogService(sharesRequestsInFlight: true);

      final first = network.run(() => service.fetchAvailability(8, from, to));
      final second = network.run(() => service.fetchAvailability(8, from, to));
      final otherPackage = network.run(
        () => service.fetchAvailability(9, from, to),
      );
      final otherRange = network.run(
        () => service.fetchAvailability(8, from, earlierEnd),
      );
      await requestsGoOut();

      expect(
        network.requestsTo(
          availabilityPath(8),
          query: {'date_from': '2027-01-01', 'date_to': '2027-12-31'},
        ),
        1,
      );
      expect(
        network.requestsTo(
          availabilityPath(8),
          query: {'date_from': '2027-01-01', 'date_to': '2027-06-30'},
        ),
        1,
      );
      expect(network.requestsTo(availabilityPath(9)), 1);

      network.answer(availabilityPath(8), jsonAnswer(200, ['2027-01-15']));
      network.answer(availabilityPath(9), jsonAnswer(200, <Object>[]));
      expect(await first, [DateTime(2027, 1, 15)]);
      expect(await second, [DateTime(2027, 1, 15)]);
      expect(await otherRange, [DateTime(2027, 1, 15)]);
      expect(await otherPackage, isEmpty);
    });
  });

  group('reportView', () {
    test('posts to the route of the views of the package, and an answer '
        'without content is enough', () async {
      final client = MockClient();
      final posted = <Uri>[];
      when(
        client.post(
          any,
          headers: anyNamed('headers'),
          body: anyNamed('body'),
          encoding: anyNamed('encoding'),
        ),
      ).thenAnswer((invocation) async {
        posted.add(invocation.positionalArguments.first as Uri);
        return http.Response('', 204);
      });

      await http.runWithClient(
        () => CatalogService(sharesRequestsInFlight: true).reportView(8),
        () => client,
      );

      expect(posted.single.path, '/servicios/8/vistas');
      verifyNever(client.get(any, headers: anyNamed('headers')));
    });
  });

  group('a CatalogService built without saying so', () {
    test('sends a request for each call, also while the first is not '
        'answered', () async {
      final service = CatalogService();

      final first = network.run(service.fetchServices);
      final second = network.run(service.fetchServices);
      final firstDays = network.run(
        () => service.fetchAvailability(8, from, to),
      );
      final secondDays = network.run(
        () => service.fetchAvailability(8, from, to),
      );
      await requestsGoOut();

      expect(network.requestsTo(catalogPath), 2);
      expect(network.requestsTo(availabilityPath(8)), 2);

      network.answer(catalogPath, jsonAnswer(200, [packageJson(8)]));
      network.answer(availabilityPath(8), jsonAnswer(200, ['2027-01-15']));
      expect((await first).single.id, 8);
      expect((await second).single.id, 8);
      expect(await firstDays, [DateTime(2027, 1, 15)]);
      expect(await secondDays, [DateTime(2027, 1, 15)]);
    });
  });
}
