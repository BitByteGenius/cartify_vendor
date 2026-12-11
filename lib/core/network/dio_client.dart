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
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );
    _dio.interceptors.add(_interceptor);
  }

  late final Dio _dio;
  final AuthInterceptor _interceptor;

  Dio get dio => _dio;

  void setOnUnauthorized(VoidCallback? callback) {
    _interceptor.setOnUnauthorized(callback);
  }
}
