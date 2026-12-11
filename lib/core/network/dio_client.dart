import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/dio_interceptors.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';

class DioClient {
  DioClient({
    required SecureStorageService storage,
    VoidCallback? onUnauthorized,
    Dio? dio,
  }) : _interceptor = AuthInterceptor(
          storage: storage,
          onUnauthorized: onUnauthorized,
        ) {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 25),
            sendTimeout: const Duration(seconds: 20),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );
    if (dio == null &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        !ApiConstants.hasCustomBaseUrl) {
      _dio.interceptors.add(_AndroidHostFallbackInterceptor(_dio));
    }
    _dio.interceptors.add(_interceptor);
  }

  late final Dio _dio;
  final AuthInterceptor _interceptor;

  Dio get dio => _dio;

  void setOnUnauthorized(VoidCallback? callback) {
    _interceptor.setOnUnauthorized(callback);
  }
}

class _AndroidHostFallbackInterceptor extends Interceptor {
  _AndroidHostFallbackInterceptor(this._dio);

  final Dio _dio;
  bool _fallbackExhausted = false;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final opts = err.requestOptions;
    final canRetry = !_fallbackExhausted &&
        opts.extra['retriedEmulatorHost'] != true &&
        opts.baseUrl.contains('localhost:5000') &&
        (err.type == DioExceptionType.connectionError ||
            err.type == DioExceptionType.connectionTimeout);

    if (!canRetry) {
      handler.next(err);
      return;
    }

    try {
      final retryOptions = opts.copyWith(
        baseUrl: ApiConstants.androidEmulatorBaseUrl,
        connectTimeout: const Duration(seconds: 3),
        extra: {...opts.extra, 'retriedEmulatorHost': true},
      );
      final response = await _dio.fetch<dynamic>(retryOptions);
      _dio.options.baseUrl = ApiConstants.androidEmulatorBaseUrl;
      handler.resolve(response);
    } on DioException catch (retryErr) {
      final stillUnreachable = retryErr.type == DioExceptionType.connectionError ||
          retryErr.type == DioExceptionType.connectionTimeout;
      if (!stillUnreachable) {
        _dio.options.baseUrl = ApiConstants.androidEmulatorBaseUrl;
        handler.next(retryErr);
        return;
      }
      _fallbackExhausted = true;
      handler.next(err);
    }
  }
}
