import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required SecureStorageService storage,
    VoidCallback? onUnauthorized,
  })  : this._storage = storage,
        this._onUnauthorized = onUnauthorized;

  final SecureStorageService _storage;
  VoidCallback? _onUnauthorized;
  final Logger _logger = Logger(printer: PrettyPrinter(methodCount: 0));
  bool _handlingUnauthorized = false;

  void setOnUnauthorized(VoidCallback? callback) {
    _onUnauthorized = callback;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    if (kDebugMode) {
      _logger.d('=> ${options.method} ${options.uri}');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      _logger.d('<= ${response.statusCode} ${response.requestOptions.uri}');
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      _logger.e(
        '<= ERROR ${err.response?.statusCode} ${err.requestOptions.uri}: ${err.message}',
      );
    }

    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final isAuthMutation = path.contains(ApiConstants.vendorLogin) ||
        path.contains(ApiConstants.vendorForgotPassword) ||
        path.contains('reset-password');

    if (statusCode == 401 && !isAuthMutation && !_handlingUnauthorized) {
      _handlingUnauthorized = true;
      try {
        await _storage.clearSession();
        _onUnauthorized?.call();
      } finally {
        _handlingUnauthorized = false;
      }
    }

    handler.next(err);
  }
}
