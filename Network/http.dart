import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Error thrown for every failed API call.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.body});

  final String message;
  final int? statusCode;
  final String? body;

  @override
  String toString() =>
      statusCode == null ? message : '$message (status $statusCode)';
}

/// Small REST client built on the `http` package.
class ApiService {
  ApiService(
    this.baseUrl, {
    http.Client? client,
    this.tokenProvider,
    this.timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;

  /// Returns the current auth token, or null when logged out.
  final String? Function()? tokenProvider;

  final http.Client _client;

  Future<dynamic> get(String endpoint, {Map<String, String>? query}) {
    return _send(
      () => _client.get(_uri(endpoint, query), headers: _headers()),
    );
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> data) {
    return _send(
      () => _client.post(
        _uri(endpoint),
        headers: _headers(hasBody: true),
        body: jsonEncode(data),
      ),
    );
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> data) {
    return _send(
      () => _client.put(
        _uri(endpoint),
        headers: _headers(hasBody: true),
        body: jsonEncode(data),
      ),
    );
  }

  /// Sends an HTTP DELETE to the server. It does not touch files on the device.
  Future<dynamic> delete(String endpoint) {
    return _send(
      () => _client.delete(_uri(endpoint), headers: _headers()),
    );
  }

  /// Call when the service is no longer needed.
  void close() => _client.close();

  Uri _uri(String endpoint, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl$endpoint');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  Map<String, String> _headers({bool hasBody = false}) {
    final token = tokenProvider?.call();
    return {
      'Accept': 'application/json',
      if (hasBody) 'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(timeout);
      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiException('Request timed out');
    } on http.ClientException {
      throw const ApiException('Network error. Check your connection.');
    }
  }

  dynamic _handleResponse(http.Response response) {
    final status = response.statusCode;

    if (status < 200 || status >= 300) {
      throw ApiException(
        'Request failed',
        statusCode: status,
        body: response.body,
      );
    }

    // 204 No Content and similar replies have nothing to decode.
    if (response.bodyBytes.isEmpty) return null;

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException('Invalid server response', statusCode: status);
    }
  }
}
