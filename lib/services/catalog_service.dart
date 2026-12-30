import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import '../abstractions/api_client.dart';
import '../models/tourist_service_model.dart';
import '../utils/date_formatter.dart';

/// Domain Service responsible for tourist package operations.
/// Interacts directly with the [ApiClient] abstraction enforcing pure JSON contracts for entity mutations.
class CatalogService {
  /// Creates the service. With [sharesRequestsInFlight], whoever asks for
  /// the catalog, or for the days of a package, while that same request has
  /// not been answered yet gets its answer instead of sending another one.
  ///
  /// The pages of a package are stacked over the cover when one is opened
  /// by its address, and each asks for the catalog: sharing makes that one
  /// request (ADR-0007). The administration does not share: its board
  /// writes and reads again at once, and a shared read could be the one
  /// from before the change.
  CatalogService({bool sharesRequestsInFlight = false})
    : _sharesRequestsInFlight = sharesRequestsInFlight;

  final ApiClient _apiClient = ApiClient();

  final bool _sharesRequestsInFlight;

  /// The request for the catalog that has not been answered yet, when the
  /// service shares it. It is not a cache: it is forgotten as soon as it
  /// ends, with an answer or with a failure.
  Future<List<TouristService>>? _servicesInFlight;

  /// The requests for the days of a package that have not been answered
  /// yet, by what they ask for: the package and the range.
  final Map<String, Future<List<DateTime>>> _availabilityInFlight = {};

  /// Fetches the list of all active and available tourist packages.
  ///
  /// A service that shares hands every caller the request already in
  /// flight, so a failure reaches all of them; the next call, such as a
  /// retry, asks the API again.
  Future<List<TouristService>> fetchServices() {
    if (!_sharesRequestsInFlight) return _requestServices();
    return _servicesInFlight ??= _requestServices().whenComplete(
      () => _servicesInFlight = null,
    );
  }

  Future<List<TouristService>> _requestServices() async {
    try {
      final response = await _apiClient.get('/servicios/');

      if (response['success']) {
        final List<dynamic> data = response['data'] ?? [];
        return data.map((json) => TouristService.fromJson(json)).toList();
      } else {
        throw Exception(response['message']);
      }
    } catch (e) {
      debugPrint('Error in CatalogService (fetchServices): $e');
      throw Exception('No pudimos cargar los paquetes.');
    }
  }

  /// The days on which the package [serviceId] can be booked, between [from]
  /// and [to].
  ///
  /// Each one is a calendar day at local midnight, so it equals
  /// `DateTime(year, month, day)`. An empty list is an answer: the API says
  /// that no day of the range can be booked. Anything that is not a list of
  /// days throws, so a failure is never taken for "no days".
  ///
  /// A service that shares hands over the request already in flight for
  /// the same package and the same range, as [fetchServices] does.
  Future<List<DateTime>> fetchAvailability(
    int serviceId,
    DateTime from,
    DateTime to,
  ) {
    final endpoint = Uri(
      path: '/servicios/$serviceId/disponibilidad',
      queryParameters: {
        'date_from': formatApiDate(from),
        'date_to': formatApiDate(to),
      },
    ).toString();

    if (!_sharesRequestsInFlight) return _requestAvailability(endpoint);
    return _availabilityInFlight[endpoint] ??= _requestAvailability(endpoint)
        .whenComplete(() {
          // A block, not an arrow: an arrow would hand the removed request
          // back to whenComplete, which would then wait for itself.
          _availabilityInFlight.remove(endpoint);
        });
  }

  Future<List<DateTime>> _requestAvailability(String endpoint) async {
    try {
      final response = await _apiClient.get(endpoint);

      if (response['success']) {
        final days = response['data'] as List;
        return days.map((day) => DateTime.parse(day.toString())).toList();
      } else {
        throw Exception(response['message']);
      }
    } catch (e) {
      debugPrint('Error in CatalogService (fetchAvailability): $e');
      throw Exception('No pudimos cargar las fechas disponibles.');
    }
  }

  /// Tells the API that the page of the package [serviceId] was opened, for
  /// the views the administration counts.
  ///
  /// It hands nothing back: the person who opened the page is told neither
  /// that it was counted nor that it was not. The route takes no body.
  Future<void> reportView(int serviceId) async {
    await _apiClient.post('/servicios/$serviceId/vistas', const {});
  }

  /// Dispatches the pure JSON payload to create a new tourist package.
  /// Enforces the new asynchronous staging architecture.
  Future<Map<String, dynamic>> createService(
    Map<String, dynamic> serviceData,
  ) async {
    return await _apiClient.post('/servicios/', serviceData);
  }

  /// Uploads binary files to the ephemeral Azure staging container.
  /// Returns a list of temporal CDN URLs to be injected into the final JSON payload.
  Future<List<String>> uploadStagingImages(List<XFile> images) async {
    try {
      // Delegating to postMultipart with empty fields, as the backend only expects the binary chunks
      final response = await _apiClient.postMultipart(
        '/servicios/upload-images/',
        {},
        images,
      );

      if (response['success']) {
        final List<dynamic> urls = response['data']['image_urls'] ?? [];
        return urls.map((url) => url.toString()).toList();
      } else {
        throw Exception(response['message']);
      }
    } catch (e) {
      debugPrint('Error in CatalogService (uploadStagingImages): $e');
      throw Exception('Fallo al subir imágenes al entorno temporal (Staging).');
    }
  }

  /// Fetches the list of inactive packages (Por Activar).
  /// Requires Admin JWT session.
  Future<List<TouristService>> fetchInactiveServices() async {
    try {
      final response = await _apiClient.get('/servicios/admin/inactivos');
      if (response['success']) {
        final List<dynamic> data = response['data'] ?? [];
        return data.map((json) => TouristService.fromJson(json)).toList();
      }
      throw Exception(response['message']);
    } catch (e) {
      debugPrint('Error in CatalogService (fetchInactiveServices): $e');
      throw Exception('Error de red al cargar paquetes inactivos.');
    }
  }

  /// Fetches the list of soft-deleted packages (Eliminados).
  /// Requires Admin JWT session.
  Future<List<TouristService>> fetchDeletedServices() async {
    try {
      final response = await _apiClient.get('/servicios/admin/eliminados');
      if (response['success']) {
        final List<dynamic> data = response['data'] ?? [];
        return data.map((json) => TouristService.fromJson(json)).toList();
      }
      throw Exception(response['message']);
    } catch (e) {
      debugPrint('Error in CatalogService (fetchDeletedServices): $e');
      throw Exception('Error de red al cargar paquetes eliminados.');
    }
  }

  /// Triggers a state mutation transitioning a package to Active.
  Future<Map<String, dynamic>> activateService(int serviceId) async {
    return await _apiClient.patch('/servicios/$serviceId/activar');
  }

  /// Triggers a state mutation transitioning a package to Inactive.
  Future<Map<String, dynamic>> deactivateService(int serviceId) async {
    return await _apiClient.patch('/servicios/$serviceId/desactivar');
  }

  /// Recovers a soft-deleted package back to the Inactive queue.
  Future<Map<String, dynamic>> recoverService(int serviceId) async {
    return await _apiClient.patch('/servicios/$serviceId/recuperar');
  }

  /// Soft deletes a package, sending it to the recycling bin.
  Future<Map<String, dynamic>> softDeleteService(int serviceId) async {
    return await _apiClient.delete('/servicios/$serviceId');
  }

  /// Dispatches the JSON payload to update an existing tourist package.
  Future<Map<String, dynamic>> updateService(
    int serviceId,
    Map<String, dynamic> serviceData,
  ) async {
    return await _apiClient.put('/servicios/$serviceId', serviceData);
  }
}
