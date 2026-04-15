import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _requestTimeout = Duration(seconds: 12);

  Future<Map<String, dynamic>> get(
    String path, {
    String? baseUrl,
    String? token,
    Map<String, String>? query,
  }) async {
    final uri = Uri.parse('${baseUrl ?? AppConfig.apiBaseUrl}$path').replace(
      queryParameters: query == null || query.isEmpty ? null : query,
    );
    try {
      final response = await _client
          .get(uri, headers: _headers(token))
          .timeout(_requestTimeout);
      return _decode(response);
    } on TimeoutException {
      throw ApiException(
        'انتهت مهلة الاتصال بالخادم. تأكد أن السيرفر يعمل على ${AppConfig.apiBaseUrl}',
      );
    } on SocketException {
      throw ApiException(
        'تعذر الوصول إلى الخادم. تأكد من تشغيل السيرفر وأن العنوان ${AppConfig.apiBaseUrl} صحيح.',
      );
    } on FormatException {
      throw ApiException('استجابة الخادم غير صالحة.');
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    String? baseUrl,
    String? token,
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('${baseUrl ?? AppConfig.apiBaseUrl}$path'),
            headers: _headers(token),
            body: jsonEncode(body ?? <String, dynamic>{}),
          )
          .timeout(_requestTimeout);
      return _decode(response);
    } on TimeoutException {
      throw ApiException(
        'انتهت مهلة الاتصال بالخادم. تأكد أن السيرفر يعمل على ${AppConfig.apiBaseUrl}',
      );
    } on SocketException {
      throw ApiException(
        'تعذر الوصول إلى الخادم. تأكد من تشغيل السيرفر وأن العنوان ${AppConfig.apiBaseUrl} صحيح.',
      );
    } on FormatException {
      throw ApiException('استجابة الخادم غير صالحة.');
    }
  }

  Map<String, String> _headers(String? token) {
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400 || decoded['success'] == false) {
      throw ApiException((decoded['message'] ?? 'Request failed.').toString());
    }
    return decoded;
  }
}
