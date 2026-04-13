import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// HTTP client dengan JWT injection otomatis dan timeout per-request.
/// [tokenProvider] dipanggil sebelum setiap request ke endpoint protected.
/// [timeout] default 15 detik — cegah isLoading stuck selamanya.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    this.tokenProvider,
    this.timeout = const Duration(seconds: 15),
  });

  final String baseUrl;
  final Future<String?> Function()? tokenProvider;
  final Duration timeout;

  Future<Map<String, String>> _buildHeaders({
    Map<String, String>? extra,
    bool withAuth = true,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (withAuth && tokenProvider != null) {
      final token = await tokenProvider!();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    if (extra != null) headers.addAll(extra);
    return headers;
  }

  Future<dynamic> get(String path, {Map<String, String>? headers}) async {
    final hdrs = await _buildHeaders(extra: headers);
    final response = await http
        .get(Uri.parse('$baseUrl$path'), headers: hdrs)
        .timeout(timeout, onTimeout: _onTimeout);
    return _decodeResponse(response);
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool withAuth = true,
  }) async {
    final hdrs = await _buildHeaders(extra: headers, withAuth: withAuth);
    final response = await http
        .post(
          Uri.parse('$baseUrl$path'),
          headers: hdrs,
          body: jsonEncode(body ?? {}),
        )
        .timeout(timeout, onTimeout: _onTimeout);
    return _decodeResponse(response);
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final hdrs = await _buildHeaders(extra: headers);
    final response = await http
        .put(
          Uri.parse('$baseUrl$path'),
          headers: hdrs,
          body: jsonEncode(body ?? {}),
        )
        .timeout(timeout, onTimeout: _onTimeout);
    return _decodeResponse(response);
  }

  Future<dynamic> delete(String path, {Map<String, String>? headers}) async {
    final hdrs = await _buildHeaders(extra: headers);
    final response = await http
        .delete(Uri.parse('$baseUrl$path'), headers: hdrs)
        .timeout(timeout, onTimeout: _onTimeout);
    return _decodeResponse(response);
  }

  /// Dipanggil saat request melebihi [timeout].
  /// Melempar [ApiException] dengan pesan yang jelas — bukan TimeoutException mentah.
  http.Response _onTimeout() {
    throw ApiException(
      message:
          'Server tidak merespons dalam ${timeout.inSeconds} detik. '
          'Pastikan backend sudah berjalan.',
      statusCode: 0,
    );
  }

  dynamic _decodeResponse(http.Response response) {
    final payload = response.body.isEmpty ? null : jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }

    final errorMsg = (payload is Map<String, dynamic>)
        ? payload['error'] as String? ?? 'Terjadi kesalahan pada server.'
        : 'Terjadi kesalahan pada server.';

    throw ApiException(message: errorMsg, statusCode: response.statusCode);
  }
}

class ApiException implements Exception {
  ApiException({required this.message, required this.statusCode});

  final String message;
  final int statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
