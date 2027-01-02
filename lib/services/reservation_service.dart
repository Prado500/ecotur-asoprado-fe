import 'package:flutter/foundation.dart';
import '../abstractions/api_client.dart';
import '../models/reservation_model.dart';
import '../utils/date_formatter.dart';

/// Talks to the reservations resource of the API: booking, paying,
/// cancelling, the tourist's own list and one reservation of it; for an
/// administrator, the list of everyone's, one of them, the record of its
/// refund, the packages to narrow the list by and the counts by state.
///
/// The calls that change something return the result of the HTTP client as it
/// is, so a ViewModel can tell a 409 from a 422 by its `statusCode`. The ones
/// that read return models, or throw an [Exception] that carries the message
/// of the HTTP client.
class ReservationService {
  final ApiClient _apiClient = ApiClient();

  /// Books the package [serviceId] for the day [date].
  ///
  /// A successful result carries the new reservation under `data`
  /// ([Reservation.fromJson] reads it). The people are not sent: the package
  /// fixes them.
  Future<Map<String, dynamic>> createReservation(
    int serviceId,
    DateTime date,
  ) async {
    return _apiClient.post('/reservas/', {
      'service_id': serviceId,
      'reservation_date': formatApiDate(date),
    });
  }

  /// Asks for the payment of the reservation [reservationId].
  ///
  /// A successful result carries the checkout under `data`
  /// ([PaymentCheckout.fromJson] reads it). Asking again while an attempt
  /// has no outcome returns that same attempt. The route takes no body.
  Future<Map<String, dynamic>> createPayment(int reservationId) async {
    return _apiClient.post('/reservas/$reservationId/pagos', const {});
  }

  /// Cancels the reservation [reservationId] of the tourist who is signed in.
  ///
  /// [expectedRefund] is what the tourist read that they get back
  /// ([Reservation.refundIfCancelled]), as the API wrote it. When it is no
  /// longer that, or the reservation can no longer be cancelled, the API
  /// answers 409 and cancels nothing.
  Future<Map<String, dynamic>> cancelReservation(
    int reservationId,
    String expectedRefund,
  ) async {
    return _apiClient.patch(
      '/reservas/$reservationId/cancelar',
      body: {'expected_refund': expectedRefund},
    );
  }

  /// The reservations of the tourist who is signed in.
  ///
  /// [group] is `upcoming`, `past`, `cancelled`, `expired` or `all`.
  /// [status] is one of the four states of a reservation, and [dateFrom] and
  /// [dateTo] are the ends of a range of days of the service, both included;
  /// each narrows the group, so looking through every reservation asks for
  /// `all`. What is not passed is not sent, and the API then uses its own
  /// value: the upcoming ones, 20 at a time.
  Future<List<Reservation>> fetchMine({
    String? group,
    String? status,
    DateTime? dateFrom,
    DateTime? dateTo,
    int? limit,
    int? offset,
  }) async {
    final response = await _apiClient.get(
      _withQuery('/reservas/mias', {
        'group': ?group,
        'status': ?status,
        'date_from': ?_day(dateFrom),
        'date_to': ?_day(dateTo),
        'limit': ?limit?.toString(),
        'offset': ?offset?.toString(),
      }),
    );
    return _read(response, _readReservations);
  }

  /// The reservation [reservationId] of the tourist who is signed in, with
  /// its payments, or `null` when the tourist has none with that id.
  ///
  /// The API answers 404 for one that does not exist and for one of someone
  /// else, without telling them apart, and 422 for a number no reservation
  /// can have: the three are the same absence, and not a failure.
  Future<Reservation?> fetchOneOfMine(int reservationId) async {
    final response = await _apiClient.get('/reservas/mias/$reservationId');
    final statusCode = response['statusCode'];
    if (statusCode == 404 || statusCode == 422) return null;
    return _read(
      response,
      (data) => Reservation.fromJson(data as Map<String, dynamic>),
    );
  }

  /// The reservations of every tourist, for an administrator.
  ///
  /// Only the [filters] that are set travel: the API rejects one that
  /// arrives empty.
  Future<List<Reservation>> fetchAll({
    ReservationFilters filters = const ReservationFilters(),
    int? limit,
    int? offset,
  }) async {
    final response = await _apiClient.get(
      _withQuery('/reservas/', {
        ...filters.toQueryParameters(),
        'limit': ?limit?.toString(),
        'offset': ?offset?.toString(),
      }),
    );
    return _read(response, _readReservations);
  }

  /// The reservation [reservationId] of any tourist, with its payments and
  /// its history, for an administrator, or `null` when there is none.
  ///
  /// The API answers 404 for one that does not exist and 422 for a number no
  /// reservation can have: both are the same absence, and not a failure.
  Future<AdminReservationDetail?> fetchOne(int reservationId) async {
    final response = await _apiClient.get('/reservas/$reservationId');
    final statusCode = response['statusCode'];
    if (statusCode == 404 || statusCode == 422) return null;
    return _read(
      response,
      (data) => AdminReservationDetail.fromJson(data as Map<String, dynamic>),
    );
  }

  /// Records that ASOPRADO gave back what it owed for the reservation
  /// [reservationId], with the [receipt] of having sent the money. It cannot
  /// be undone or corrected (ADR-0015).
  ///
  /// A successful result carries the refund under `data`
  /// ([RecordedRefund.fromJson] reads it). When nothing is owed, or it was
  /// already recorded, the API answers 409.
  Future<Map<String, dynamic>> recordRefund(
    int reservationId,
    String receipt,
  ) async {
    return _apiClient.patch(
      '/reservas/$reservationId/devolucion',
      body: {'refund_receipt': receipt},
    );
  }

  /// Every package, also the inactive ones and the ones in the bin, for an
  /// administrator to narrow the list by. The route also brings the metrics
  /// of each one, which are not read here.
  Future<List<PackageChoice>> fetchPackageChoices() async {
    final response = await _apiClient.get('/reservas/por-paquete');
    return _read(
      response,
      (data) => [
        for (final package
            in (data as Map<String, dynamic>)['packages'] as List)
          PackageChoice.fromJson(package as Map<String, dynamic>),
      ],
    );
  }

  /// How many reservations are in each state, for an administrator.
  ///
  /// [createdFrom] and [createdTo] narrow the count by the day a reservation
  /// was created. Both are optional, and one that is not passed is not sent.
  Future<ReservationStatusCounts> fetchCountsByStatus({
    DateTime? createdFrom,
    DateTime? createdTo,
  }) async {
    final response = await _apiClient.get(
      _withQuery('/reservas/por-estado', {
        'created_from': ?_day(createdFrom),
        'created_to': ?_day(createdTo),
      }),
    );
    return _read(
      response,
      (data) => ReservationStatusCounts.fromJson(data as Map<String, dynamic>),
    );
  }

  /// The address of [path] with [query] behind it, encoded.
  ///
  /// An empty query is left out altogether: [Uri] would otherwise end the
  /// address with a lone `?`.
  String _withQuery(String path, Map<String, String> query) {
    return Uri(
      path: path,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  String? _day(DateTime? date) => date == null ? null : formatApiDate(date);

  List<Reservation> _readReservations(dynamic data) {
    return [
      for (final row in data as List)
        Reservation.fromJson(row as Map<String, dynamic>),
    ];
  }

  /// What [parse] makes of the data of a [response] of the HTTP client.
  ///
  /// Throws with the message of the response when the request failed, and
  /// with a message of its own when the data does not have the shape of the
  /// contract.
  T _read<T>(Map<String, dynamic> response, T Function(dynamic data) parse) {
    if (response['success'] != true) {
      throw Exception(response['message']);
    }
    try {
      return parse(response['data']);
    } catch (e) {
      debugPrint('Error in ReservationService reading a response: $e');
      throw Exception('No pudimos leer la respuesta del servidor.');
    }
  }
}
