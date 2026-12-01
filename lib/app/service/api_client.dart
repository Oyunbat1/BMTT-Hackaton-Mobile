import 'package:dio/dio.dart';
import 'package:get/get.dart' show GetxService;

import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.status});

  final String message;
  final int? status;

  @override
  String toString() => message;
}

/// Thin wrapper over Dio. Every call returns the JSON map or throws [ApiException]
/// carrying the backend's `{ "error": "..." }` text.
class ApiClient extends GetxService {
  ApiClient() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: '${AppConfig.apiUrl}/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
    ),
  );

  String? token;

  /// Set by AuthService: called when a logged-in request gets 401 (token expired).
  void Function()? onUnauthorized;

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, [Object? body]) =>
      _send(() => _dio.post<dynamic>(path, data: body));

  Future<Map<String, dynamic>> patch(String path, [Object? body]) =>
      _send(() => _dio.patch<dynamic>(path, data: body));

  Future<Map<String, dynamic>> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final Response<dynamic> res = await call();
      return Map<String, dynamic>.from(res.data as Map<dynamic, dynamic>);
    } on DioException catch (e) {
      final int? status = e.response?.statusCode;
      final dynamic data = e.response?.data;
      if (status == 401 && token != null) onUnauthorized?.call();
      if (data is Map && data['error'] is String) {
        throw ApiException(data['error'] as String, status: status);
      }
      throw ApiException(
        status == null
            ? 'Сервертэй холбогдож чадсангүй. Интернэтээ шалгана уу.'
            : 'Алдаа гарлаа ($status). Дахин оролдоно уу.',
        status: status,
      );
    }
  }
}
