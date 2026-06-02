import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../env/app_env.dart';
import '../storage/app_storage.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppEnv.apiUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        responseBody: true,
        requestBody: true,
        error: true,
      ),
    );
  }

  dio.interceptors.add(_AuthInterceptor(dio));

  return dio;
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._dio);
  final Dio _dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await AppStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await AppStorage.getRefreshToken();
        if (refreshToken == null) {
          await AppStorage.clearTokens();
          handler.next(err);
          return;
        }

        final response = await _dio.post(
          '/auth/refresh',
          data: {'refresh_token': refreshToken},
          options: Options(headers: {'Authorization': ''}),
        );

        final newAccess  = response.data['access_token']  as String;
        final newRefresh = response.data['refresh_token'] as String;

        await AppStorage.saveTokens(access: newAccess, refresh: newRefresh);

        // Retry original request
        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newAccess';
        final retryResponse = await _dio.fetch(retryOptions);
        handler.resolve(retryResponse);
        return;
      } catch (_) {
        await AppStorage.clearTokens();
      }
    }
    handler.next(err);
  }
}

class ApiException implements Exception {
  ApiException({required this.message, required this.statusCode});
  final String message;
  final int statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

ApiException mapDioError(DioException e) {
  final statusCode = e.response?.statusCode ?? 0;
  final data = e.response?.data;
  final msg = (data is Map) ? (data['detail'] ?? data['message'] ?? 'Unknown error').toString()
                            : e.message ?? 'Network error';
  return ApiException(message: msg, statusCode: statusCode);
}
