import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Where the OG BANDITS 47 API lives. Override per build with
/// `--dart-define=API_BASE_URL=https://api.example.com/api`.
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://153.75.246.113:4016/api',
  );
}

/// A failed API call. [message] is written for customers and can be shown
/// as-is.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.fields = const {}});

  static const String offlineMessage =
      "We couldn't reach OG BANDITS 47. Check your connection and try again.";
  static const String genericMessage =
      'Something went wrong. Please try again.';

  /// HTTP status, or null when the server couldn't be reached.
  final int? statusCode;
  final String message;

  /// First message per field, from the API's `fields` object.
  final Map<String, String> fields;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Thin JSON client for the API.
///
/// Every error leaves the API as `{ error: string, fields?: { [field]: string[] } }`,
/// which is turned into an [ApiException] here.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String baseUrl = ApiConfig.baseUrl,
    this.timeout = const Duration(seconds: 20),
  }) : _http = httpClient ?? http.Client(),
       _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl;

  final http.Client _http;
  final String _baseUrl;
  final Duration timeout;

  /// Session token sent as `Authorization: Bearer <token>` while signed in.
  String? token;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, Object?>? body,
  ]) => _send('POST', path, body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) async {
    final request = http.Request(method, Uri.parse('$_baseUrl$path'))
      ..headers['Accept'] = 'application/json';
    final token = this.token;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on TimeoutException {
      throw const ApiException(ApiException.offlineMessage);
    } on http.ClientException {
      throw const ApiException(ApiException.offlineMessage);
    }

    final json = _decode(response);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json ?? const {};
    }
    throw ApiException(
      _string(json?['error']) ?? ApiException.genericMessage,
      statusCode: response.statusCode,
      fields: _fieldErrors(json?['fields']),
    );
  }

  static Map<String, dynamic>? _decode(http.Response response) {
    if (response.body.isEmpty) return null; // e.g. 204 from logout
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null; // e.g. an HTML error page from a proxy
    }
  }

  static String? _string(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static Map<String, String> _fieldErrors(Object? fields) {
    if (fields is! Map) return const {};
    return {
      for (final MapEntry(:key, :value) in fields.entries)
        if (key is String && value is List && value.isNotEmpty)
          key: ?_string(value.first),
    };
  }
}
