import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _http = httpClient ?? http.Client();

  static const _envUrl = String.fromEnvironment('API_URL');

  /// Environment-specific API base URL:
  /// - `--dart-define=API_URL=...` always wins (use it for production HTTPS
  ///   or a physical device pointing at your machine's LAN IP).
  /// - The Android emulator reaches the host machine at 10.0.2.2.
  /// - Web, iOS simulator and desktop use localhost.
  static String get defaultBaseUrl {
    if (_envUrl.isNotEmpty) return _envUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  final String baseUrl;
  final Duration timeout;
  final http.Client _http;
  String? token;

  Map<String, String> get _headers => {
        'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    try {
      return await _send(() => _http.get(_uri(path, query), headers: _headers));
    } on ApiException catch (error) {
      // Retry once on a network failure - GET is safe to repeat.
      if (error.statusCode == 0) {
        return _send(() => _http.get(_uri(path, query), headers: _headers));
      }
      rethrow;
    }
  }

  Future<dynamic> post(String path, {Object? body}) {
    return _send(
      () => _http.post(
        _uri(path),
        headers: _headers,
        body: jsonEncode(body ?? {}),
      ),
    );
  }

  Future<dynamic> put(String path, {Object? body}) {
    return _send(
      () => _http.put(
        _uri(path),
        headers: _headers,
        body: jsonEncode(body ?? {}),
      ),
    );
  }

  Future<dynamic> delete(String path) {
    return _send(() => _http.delete(_uri(path), headers: _headers));
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw ApiException(
        0,
        'The server took too long to respond. Check your connection and try again.',
      );
    } on http.ClientException {
      throw ApiException(
        0,
        'Could not reach the server. Check your connection and API URL.',
      );
    }
    return _decode(response);
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl$path');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: {...uri.queryParameters, ...query});
  }

  dynamic _decode(http.Response response) {
    final Object? body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      throw ApiException(response.statusCode, 'Unexpected response from server');
    }

    if (response.statusCode >= 400) {
      final message = body is Map<String, dynamic>
          ? (body['error'] as String? ?? 'Request failed')
          : 'Request failed';
      throw ApiException(response.statusCode, message);
    }
    return body;
  }
}
