import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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
  LibraryApi({
    http.Client? client,
    String? baseUrl,
    FlutterSecureStorage? storage,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? Env.apiBaseUrl,
       _storage = storage ?? const FlutterSecureStorage();
  static final shared = LibraryApi();
  final http.Client _client;
  final String _baseUrl;
  final FlutterSecureStorage _storage;
  String? _token;
  bool _restoring = false;
  bool _loggingOut = false;
  void Function()? onSessionExpired;

  // Separate sessions for different API environments.
  String get _tokenKey => 'library.session.token:$_baseUrl';

  Future<void> clearSession() async {
    _token = null;
    await _storage.delete(key: _tokenKey);
  }

  /// A missing or rejected token is signed out. Network/server errors retain
  /// the stored token so that someone can retry without entering a password.
  Future<bool> restoreSession(String language) async {
    _restoring = true;
    try {
      final saved = await _storage.read(key: _tokenKey);
      _token = saved == null || saved.isEmpty ? null : saved;
      if (_token == null) return false;
      await me(language);
      return true;
    } on ApiFailure catch (error) {
      if (error.status == 401 && _token == null) return false;
      _token = null;
      rethrow;
    } catch (_) {
      _token = null;
      rethrow;
    } finally {
      _restoring = false;
    }
  }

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
    final requestToken = authenticated ? _token : null;
    if (authenticated && requestToken == null) {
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
      if (authenticated) 'Authorization': 'Bearer $requestToken',
    });
    if (body != null) request.body = jsonEncode(body);
    final response = await _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 12));
    if (authenticated && response.statusCode == 401 && requestToken == _token) {
      // Invalidate even if a proxy sends a non-JSON 401.
      await clearSession();
      if (!_restoring && !_loggingOut) onSessionExpired?.call();
    }
    if (authenticated && response.statusCode == 401) {
      // A 401 is authoritative even if the body is not JSON.
      String message = 'Sign in required';
      try {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body is Map && body['message'] is String) {
          message = body['message'] as String;
        }
      } on FormatException {
        // Keep the fallback message.
      }
      throw ApiFailure(401, message);
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected an API object');
    }
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        (expectedStatus != null && response.statusCode != expectedStatus) ||
        decoded['success'] != true) {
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
    await _storage.write(key: _tokenKey, value: token);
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

  Future<void> deleteAccount(String password, String language) async {
    await request(
      'DELETE',
      Endpoints.deleteAccount,
      language,
      body: {'password': password},
      authenticated: true,
      expectedStatus: 200,
    );
    await clearSession();
  }

  Future<void> logout(String language) async {
    _loggingOut = true;
    try {
      if (signedIn) {
        await request('POST', Endpoints.logout, language, authenticated: true);
      }
    } on Exception {
      // When offline, the server cannot revoke the token, but this device
      // must still forget it so that the user can sign out.
    } finally {
      try {
        await clearSession();
      } finally {
        _loggingOut = false;
      }
    }
  }
}
