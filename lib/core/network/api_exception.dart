import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;

  factory ApiException.fromDioError(DioException error) {
    String message = 'Something went wrong. Please try again.';
    String? code;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message =
            'Connection timeout. Unable to reach the server. Please check your connection and server URL.';
        break;
      case DioExceptionType.badResponse:
        final data = error.response?.data;
        if (data is Map) {
          message = (data['message'] ?? data['error'] ?? message).toString();
          code = data['code']?.toString();
        }
        break;
      case DioExceptionType.cancel:
        message = 'Request was cancelled.';
        break;
      case DioExceptionType.connectionError:
        message =
            'Unable to connect to server. Please ensure the backend is running and reachable.';
        break;
      default:
        message = 'Unexpected network error occurred.';
        break;
    }

    return ApiException(
      message: message,
      statusCode: error.response?.statusCode,
      code: code,
    );
  }

  @override
  String toString() => message;
}
