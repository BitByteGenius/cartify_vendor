import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._storage,
    this._onUnauthorized,
  });

  final SecureStorageService _storage;
  VoidCallback? _onUnauthorized;
  final Logger _logger = Logger(printer: PrettyPrinter(methodCount: 0));
  bool _handlingUnauthorized = false;
  Future<String?>? _refreshInFlight;

  void setOnUnauthorized(VoidCallback? callback) {
    _onUnauthorized = callback;
  }

  Future<String?> _attemptTokenRefresh(String baseUrl) async {
    if (_refreshInFlight != null) {
      return _refreshInFlight;
    }

    final completer = Completer<String?>();
    _refreshInFlight = completer.future;

    () async {
      try {
        final refreshToken = await _storage.getRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) {
          completer.complete(null);
          return;
        }

        final refreshDio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 25),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );

        final response = await refreshDio.post(
          ApiConstants.vendorRefresh,
          data: {'refreshToken': refreshToken},
        );

        final body = response.data;
        if (body is Map && body['data'] is Map) {
          final data = Map<String, dynamic>.from(body['data'] as Map);
          final newToken = (data['token'] ?? '').toString();
          final newRefresh = (data['refreshToken'] ?? '').toString();
          if (newToken.isNotEmpty) {
            await _storage.saveToken(newToken);
            if (newRefresh.isNotEmpty) {
              await _storage.saveRefreshToken(newRefresh);
            }
            completer.complete(newToken);
            return;
          }
        }
        completer.complete(null);
      } catch (_) {
        completer.complete(null);
      } finally {
        _refreshInFlight = null;
      }
    }();

    return completer.future;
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
    final alreadyRetried = err.requestOptions.extra['_authRetried'] == true;
    final isAuthMutation = path.contains(ApiConstants.vendorLogin) ||
        path.contains(ApiConstants.vendorRefresh) ||
        path.contains(ApiConstants.vendorForgotPassword) ||
        path.contains('reset-password');

    if (statusCode == 401 && !isAuthMutation && !alreadyRetried) {
      if (err.requestOptions.data is! FormData) {
        final newToken = await _attemptTokenRefresh(err.requestOptions.baseUrl);
        if (newToken != null && newToken.isNotEmpty) {
          try {
            final opts = err.requestOptions;
            opts.headers['Authorization'] = 'Bearer $newToken';
            opts.extra['_authRetried'] = true;

            final retryDio = Dio(
              BaseOptions(
                baseUrl: opts.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 25),
              ),
            );
            final retryResponse = await retryDio.fetch(opts);
            handler.resolve(retryResponse);
            return;
          } on DioException catch (retryErr) {
            handler.next(retryErr);
            return;
          } catch (_) {
            // Fall through to unauthorized cleanup below
          }
        }
      }
    }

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
