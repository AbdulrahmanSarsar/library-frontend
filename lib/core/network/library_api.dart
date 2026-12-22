import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import 'endpoints.dart';

class ApiFailure implements Exception {
  const ApiFailure(this.status, this.message);
  final int status;
  final String message;
  @override
  String toString() => message;
}

class LibraryApi {
  LibraryApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? Env.apiBaseUrl;
  static final shared = LibraryApi();
  final http.Client _client;
  final String _baseUrl;
  String? _token;

  bool get signedIn => _token != null;

  Future<Map<String, dynamic>> request(
    String method,
    String path,
    String language, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool authenticated = false,
    int? expectedStatus,
  }) async {
    if (authenticated && _token == null) {
      throw const ApiFailure(401, 'Sign in required');
    }
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    if ((authenticated || method != 'GET') &&
        uri.scheme != 'https' &&
        !const ['localhost', '127.0.0.1', '10.0.2.2'].contains(uri.host)) {
      throw const ApiFailure(0, 'HTTPS is required for this request.');
    }
    final request = http.Request(method, uri);
    request.headers.addAll({
      'Accept': 'application/json',
      'Accept-Language': language,
      if (body != null) 'Content-Type': 'application/json',
      if (authenticated) 'Authorization': 'Bearer $_token',
    });
    if (body != null) request.body = jsonEncode(body);
    final response = await _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 12));
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected an API object');
    }
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        (expectedStatus != null && response.statusCode != expectedStatus) ||
        decoded['success'] != true) {
      if (authenticated && response.statusCode == 401) _token = null;
      final message = decoded['message'] as String?;
      if (decoded['code'] == 'insufficient_stock' &&
          message != null &&
          message.isNotEmpty) {
        throw ApiFailure(response.statusCode, message);
      }
      final errors = decoded['errors'];
      final first = errors is Map && errors.isNotEmpty
          ? errors.values.first
          : null;
      throw ApiFailure(
        response.statusCode,
        first is List && first.isNotEmpty
            ? first.first.toString()
            : message ?? 'Request failed',
      );
    }
    return decoded;
  }

  Future<void> authenticate(
    String endpoint,
    Map<String, dynamic> body,
    String language,
  ) async {
    final payload = await request('POST', endpoint, language, body: body);
    final data = payload['data'] as Map<String, dynamic>;
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const FormatException('Missing token');
    }
    _token = token;
  }

  Future<Map<String, dynamic>> me(String language) async =>
      (await request(
            'GET',
            Endpoints.me,
            language,
            authenticated: true,
          ))['data']
          as Map<String, dynamic>;

  Future<void> logout(String language) async {
    await request('POST', Endpoints.logout, language, authenticated: true);
    _token = null;
  }
}
