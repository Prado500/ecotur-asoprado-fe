import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:cross_file/cross_file.dart';
import '../services/session_service.dart';

/// Centralized HTTP client abstraction.
/// Handles base URL resolution, JWT token injection, and standard error parsing.
///
/// It never touches the stored token: it asks the session for it on every
/// request and, when the API rejects it, tells the session to close (ADR-0004).
class ApiClient {
  /// Creates a client that sends the token of [session].
  ///
  /// Without one it uses the shared session of the application; a test passes
  /// its own.
  ApiClient({SessionService? session})
    : _session = session ?? SessionService.shared;

  /// How long a request waits for its answer before it counts as one that
  /// got none. The upload of photos has no limit: how long it takes depends
  /// on their size.
  static const Duration _answerTimeLimit = Duration(seconds: 30);

  final SessionService _session;

  /// Resolves the base URL dynamically based on the environment (CI/CD or local).
  String get _baseUrl {
    const String pipelineUrl = String.fromEnvironment('API_URL');
    if (pipelineUrl.isNotEmpty) return pipelineUrl;

    String url = dotenv.env['API_URL'] ?? 'http://localhost:8000';
    if (!kIsWeb && url.contains('localhost')) {
      return url.replaceAll('localhost', '10.0.2.2');
    }
    return url;
  }

  /// Executes an HTTP POST request with automatic token injection.
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _request('POST', endpoint, body: body);
  }

  /// Executes a multipart/form-data POST request for binary file uploads.
  Future<Map<String, dynamic>> postMultipart(
    String endpoint,
    Map<String, String> fields,
    List<XFile> files,
  ) async {
    try {
      final token = await _session.readToken();

      final uri = Uri.parse('$_baseUrl$endpoint');
      var request = http.MultipartRequest('POST', uri);

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Inject standard string fields
      request.fields.addAll(fields);

      // Inject binary streams
      for (var file in files) {
        final byteStream = await file.readAsBytes();

        // Extraer la extensión para determinar el MIME type correcto
        final extension = file.name.split('.').last.toLowerCase();
        String mimeType = 'image/jpeg'; // Fallback seguro

        if (extension == 'png') {
          mimeType = 'image/png';
        } else if (extension == 'webp') {
          mimeType = 'image/webp';
        } else if (extension == 'gif') {
          mimeType = 'image/gif';
        }

        final mimeParts = mimeType.split('/');

        request.files.add(
          http.MultipartFile.fromBytes(
            'images',
            byteStream,
            filename: file.name,
            contentType: http.MediaType(mimeParts[0], mimeParts[1]),
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      await _closeSessionIfRejected(response, carriedToken: token != null);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decodedData = response.bodyBytes.isNotEmpty
            ? json.decode(utf8.decode(response.bodyBytes))
            : {};
        return {'success': true, 'data': decodedData};
      } else {
        return _handleApiError(response);
      }
    } catch (e) {
      debugPrint('HTTP Multipart Client Error: $e');
      return {
        'success': false,
        'message': 'Falla al procesar la subida de archivos.',
      };
    }
  }

  /// Executes an HTTP GET request with automatic token injection.
  Future<Map<String, dynamic>> get(String endpoint) async {
    return _request('GET', endpoint);
  }

  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _request('PUT', endpoint, body: body);
  }

  Future<Map<String, dynamic>> patch(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    return _request('PATCH', endpoint, body: body);
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    return _request('DELETE', endpoint);
  }

  /// Internal method to handle the actual HTTP request and response parsing.
  ///
  /// Asking and reading fail apart. When asking fails no response arrived, or
  /// not within [_answerTimeLimit] (one that arrives later is dropped),
  /// and the result carries no `statusCode`: the client cannot know why (a
  /// 500 without CORS headers reaches a browser the same way), so the message
  /// states no cause. When a response arrived and could not be read, the
  /// result carries its `statusCode`.
  Future<Map<String, dynamic>> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final String? token;
    final http.Response response;

    try {
      token = await _session.readToken();

      final headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

      final uri = Uri.parse('$_baseUrl$endpoint');

      final answer = switch (method) {
        'POST' => http.post(uri, headers: headers, body: json.encode(body)),
        'PUT' => http.put(uri, headers: headers, body: json.encode(body)),
        'PATCH' => http.patch(
          uri,
          headers: headers,
          body: body != null ? json.encode(body) : null,
        ),
        'DELETE' => http.delete(uri, headers: headers),
        _ => http.get(uri, headers: headers),
      };
      response = await answer.timeout(_answerTimeLimit);
    } catch (e) {
      debugPrint('HTTP Client Error: $e');
      return {
        'success': false,
        'message':
            'No recibimos respuesta del servidor. Inténtalo de nuevo en un '
            'momento.',
      };
    }

    await _closeSessionIfRejected(response, carriedToken: token != null);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final decodedData = response.bodyBytes.isNotEmpty
            ? json.decode(utf8.decode(response.bodyBytes))
            : {};
        return {'success': true, 'data': decodedData};
      } catch (e) {
        debugPrint('HTTP Client Error reading the response: $e');
        return _unreadableResponse(response);
      }
    }
    return _handleApiError(response);
  }

  /// Ends the session when the API answers 401 to a request that carried the
  /// token: the API no longer accepts it, and every later request would fail
  /// the same way.
  ///
  /// A 401 to a request without a token (a wrong password) changes nothing.
  Future<void> _closeSessionIfRejected(
    http.Response response, {
    required bool carriedToken,
  }) async {
    if (response.statusCode == 401 && carriedToken) {
      await _session.expire();
    }
  }

  /// The result for a response that arrived and whose body could not be read.
  ///
  /// It carries the status code, in the message too, because that is all the
  /// client knows about it.
  Map<String, dynamic> _unreadableResponse(http.Response response) {
    return {
      'success': false,
      'message':
          'El servidor respondió (código ${response.statusCode}), pero no '
          'pudimos leer su respuesta.',
      'statusCode': response.statusCode,
    };
  }

  /// Standardizes error responses from the FastAPI backend.
  /// Intelligently parses both standard HTTPExceptions ('detail') and custom Pydantic handlers ('detalle').
  ///
  /// Besides the message, every result carries the `statusCode` of the
  /// response, and a validation error also carries, under `field`, the name of
  /// the input the API rejected (`raw_field`). With them a ViewModel can tell
  /// a conflict from a validation error and flag the input where it was typed.
  Map<String, dynamic> _handleApiError(http.Response response) {
    try {
      final data = json.decode(utf8.decode(response.bodyBytes));
      String errorMessage =
          'Error en el servidor (Código: ${response.statusCode})';

      // 1. Customized exception handling (Pydantic RequestValidationError)
      //  Backend JSON response to this kind of exception: {"detalle": [{"raw_field": "...", "message": "..."}]}
      if (data['detalle'] != null &&
          data['detalle'] is List &&
          (data['detalle'] as List).isNotEmpty) {
        final firstError = data['detalle'][0] as Map<String, dynamic>;
        errorMessage =
            firstError['message']?.toString() ??
            'Error de validación en el formulario.';
        return {
          'success': false,
          'message': errorMessage,
          'statusCode': response.statusCode,
          'field': firstError['raw_field']?.toString(),
        };
      }

      // 2. Standard exception handling (FastAPI HTTPExceptions / IntegrityError)
      // Backend JSON response to this kind of exception: {"detail": "Su sesión ha expirado..."}
      if (data['detail'] != null) {
        if (data['detail'] is String) {
          errorMessage = data['detail'];
        } else if (data['detail'] is List &&
            (data['detail'] as List).isNotEmpty) {
          // Fallback if there ever is a native 422 exception code uncaught by both handlers.
          final firstError = data['detail'][0] as Map<String, dynamic>;
          errorMessage =
              firstError['msg']?.toString() ?? 'Error de validación.';
        }
      }

      return {
        'success': false,
        'message': errorMessage,
        'statusCode': response.statusCode,
      };
    } catch (_) {
      return _unreadableResponse(response);
    }
  }
}
