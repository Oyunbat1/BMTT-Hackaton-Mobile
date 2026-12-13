import 'dart:typed_data';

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
      _send(path, () => _dio.get<dynamic>(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, [Object? body]) =>
      _send(path, () => _dio.post<dynamic>(path, data: body));

  Future<Map<String, dynamic>> patch(String path, [Object? body]) =>
      _send(path, () => _dio.patch<dynamic>(path, data: body));

  Future<Map<String, dynamic>> delete(String path) => _send(path, () => _dio.delete<dynamic>(path));

  /// Raw bytes as the body (profile photo upload).
  Future<Map<String, dynamic>> postBytes(String path, Uint8List bytes, String contentType) => _send(
    path,
    () => _dio.post<dynamic>(
      path,
      data: Stream<List<int>>.value(bytes),
      options: Options(contentType: contentType, headers: <String, dynamic>{Headers.contentLengthHeader: bytes.length}),
    ),
  );

  /// Raw bytes of a protected file (a voice recording). [url] is a full URL.
  Future<Uint8List> getBytes(String path) async {
    try {
      final Response<List<int>> res = await _dio.get<List<int>>(
        path,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(res.data ?? <int>[]);
    } on DioException {
      throw ApiException('Файлыг татаж чадсангүй');
    }
  }

  /// Headers for loading a protected image with Image.network.
  Map<String, String> get authHeaders =>
      token == null ? <String, String>{} : <String, String>{'Authorization': 'Bearer $token'};

  Future<Map<String, dynamic>> _send(String path, Future<Response<dynamic>> Function() call) async {
    try {
      final Response<dynamic> res = await call();
      return Map<String, dynamic>.from(res.data as Map<dynamic, dynamic>);
    } on DioException catch (e) {
      final int? status = e.response?.statusCode;
      final dynamic data = e.response?.data;
      // A 401 from /auth/* is a wrong password (e.g. turning Face ID on), not an expired session.
      if (status == 401 && token != null && !path.startsWith('/auth/')) onUnauthorized?.call();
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
