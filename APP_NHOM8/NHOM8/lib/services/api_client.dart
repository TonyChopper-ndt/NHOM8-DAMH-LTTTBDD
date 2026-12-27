// Lop goi API dung chung.
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

/// Loi khi goi API. [message] la cau tieng Viet de hien len man hinh.
/// [statusCode] = 0 nghia la khong ket noi duoc may chu.
class ApiException implements Exception {
  const ApiException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}

/// Goi API: get, post, put, delete. [path] bat dau bang "/TenController".
/// Tra ve JSON da giai ma, hoac null neu API khong tra gi (204).
class ApiClient {
  static const Duration timeout = Duration(seconds: 10);
  static const String _noConnection = 'Không kết nối được máy chủ.';
  static const String _unsureSaved =
      'Không kết nối được máy chủ. Chưa rõ đã lưu chưa, hãy tải lại để kiểm tra.';

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, Object? body) =>
      _send('POST', path, body: body);

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, String>? query,
  }) => _send('PUT', path, body: body, query: query);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
  }) async {
    // Lenh ghi khong bao gio tu gui lai.
    final lostMessage = method == 'GET' ? _noConnection : _unsureSaved;
    final encodedBody = body == null ? null : jsonEncode(body);
    final http.Response response;
    final client = http.Client();
    try {
      var uri = Uri.parse('${ApiConfig.baseUrl}$path');
      if (query != null && query.isNotEmpty) {
        uri = uri.replace(queryParameters: query);
      }
      final request = http.Request(method, uri);
      if (encodedBody != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = encodedBody;
      }
      response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } catch (_) {
      throw ApiException(lostMessage, 0);
    } finally {
      client.close();
    }

    final code = response.statusCode;
    final text = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    Object? data;
    if (text.isNotEmpty) {
      try {
        data = jsonDecode(text);
      } on FormatException {
        // Khong phai JSON, vi du trang loi cua Conveyor.
        throw ApiException(lostMessage, 0);
      }
    }
    if (code >= 200 && code < 300) return data;
    if (data is Map && data['message'] is String) {
      throw ApiException(data['message'] as String, code);
    }
    if (text.isEmpty && code >= 502) throw ApiException(lostMessage, 0);
    throw ApiException('Máy chủ báo lỗi $code.', code);
  }
}
