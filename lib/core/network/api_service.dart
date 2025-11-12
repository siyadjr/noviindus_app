// lib/core/network/api_service.dart
import 'dart:developer';
import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio;
  // Ensure trailing slash so path joins correctly
  static const String _baseUrl = 'https://frijo.noviindus.in/api/';

  ApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      ) {
    log('🚀 ApiService initialized with baseUrl: $_baseUrl');

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (opts, handler) {
          log('➡️ REQUEST: ${opts.method} ${opts.baseUrl}${opts.path}');
          log('   Full URL would be: ${opts.baseUrl}${opts.path}');
          log('   Headers: ${opts.headers}');
          if (opts.data != null) log('   Body: ${opts.data}');
          handler.next(opts);
        },
        onResponse: (res, handler) {
          log('⬅️ RESPONSE: ${res.statusCode} ${res.requestOptions.path}');
          log('   Data: ${res.data}');
          handler.next(res);
        },
        onError: (err, handler) {
          log('❌ DIO ERROR: ${err.type} ${err.message}');
          log('   Error: ${err.error}');
          if (err.response != null) {
            log('   Status: ${err.response?.statusCode}');
            log('   Data: ${err.response?.data}');
          }
          handler.next(err);
        },
      ),
    );
  }

  /// POST with JSON data
  Future<Response> post(
    String path, {
    Map<String, dynamic>? data,
    String? token,
  }) async {
    log('📡 POST -> $path');
    log('📦 Data: $data');
    log('🔗 Full URL: $_baseUrl$path');

    final options = token != null
        ? Options(
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
        : Options(headers: {'Content-Type': 'application/json'});

    try {
      log('📤 Sending JSON request...and the data is : $data');
      final response = await _dio.post(path, data: data, options: options);
      log('✅ RESPONSE STATUS: ${response.statusCode}');
      return response;
    } on DioException catch (e) {
      log('❌ ERROR in post: ${e.message}');
      rethrow;
    } catch (e) {
      log('❌ Unknown error in post: $e');
      rethrow;
    }
  }

  /// POST with upload progress handler
  Future<Response> postFormWithProgress(
    String path,
    FormData data, {
    String? token,
    void Function(int sent, int total)? onSendProgress,
  }) {
    final options = token != null
        ? Options(headers: {'Authorization': 'Bearer $token'})
        : null;
    return _dio.post(
      path,
      data: data,
      options: options,
      onSendProgress: onSendProgress,
    );
  }

  Future<Response> get(String path, {String? token}) {
    final options = token != null
        ? Options(headers: {'Authorization': 'Bearer $token'})
        : null;
    return _dio.get(path, options: options);
  }

  /// Optional helper to set token globally after login:
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }
}
