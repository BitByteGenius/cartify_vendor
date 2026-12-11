import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl.endsWith('/') ? _envBaseUrl : '$_envBaseUrl/';
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api/';
    }
    return 'http://localhost:5000/api/';
  }

  // Vendor Authentication endpoints
  static const String vendorLogin = 'vendor/auth/login';
  static const String vendorMe = 'vendor/auth/me';
  static const String vendorLogout = 'vendor/auth/logout';
  static const String vendorForgotPassword = 'vendor/auth/forgot-password';
  static String vendorResetPassword(String token) =>
      'vendor/auth/reset-password/$token';
}
