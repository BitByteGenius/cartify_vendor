import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/providers/auth_api_provider.dart';

class AuthRepository {
  AuthRepository({
    required this._api,
    required this._storage,
  });

  final AuthApiProvider _api;
  final SecureStorageService _storage;

  Future<VendorUserModel> login({
    required String identifier,
    required String password,
  }) async {
    final response = await _api.login(
      identifier: identifier.trim(),
      password: password,
    );

    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid login response from server.');
    }

    final data = Map<String, dynamic>.from(body['data'] as Map);
    final token = (data['token'] ?? '').toString();
    final refreshToken = (data['refreshToken'] ?? '').toString();
    final rawUser = data['user'];

    if (token.isEmpty || rawUser is! Map) {
      throw const ApiException(message: 'Authentication token missing.');
    }

    final user = VendorUserModel.fromJson(Map<String, dynamic>.from(rawUser));
    if (user.role != 'vendor') {
      throw const ApiException(
        message: 'Access denied. Vendor account required.',
        statusCode: 403,
      );
    }
    if (user.assignedCity == null || user.assignedCity!.id.isEmpty) {
      throw const ApiException(
        message: 'No city assigned to this vendor. Contact Super Admin.',
        statusCode: 403,
      );
    }

    await _storage.saveToken(token);
    if (refreshToken.isNotEmpty) {
      await _storage.saveRefreshToken(refreshToken);
    }
    await _storage.saveUserMap(user.toJson());
    return user;
  }

  Future<VendorUserModel?> restoreSession() async {
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await _api.fetchSession();
      final body = response.data;
      if (body is! Map || body['data'] is! Map) {
        await _storage.clearSession();
        return null;
      }

      final data = Map<String, dynamic>.from(body['data'] as Map);
      final rawUser = data['user'];
      if (rawUser is! Map) {
        await _storage.clearSession();
        return null;
      }

      final user = VendorUserModel.fromJson(Map<String, dynamic>.from(rawUser));
      if (user.role != 'vendor' || user.assignedCity == null) {
        await _storage.clearSession();
        return null;
      }

      await _storage.saveUserMap(user.toJson());
      return user;
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.isForbidden) {
        await _storage.clearSession();
        return null;
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final token = await _storage.getToken();
      if (token != null && token.isNotEmpty) {
        await _api.logout();
      }
    } catch (_) {
      // Always clear local credentials even if server is unreachable.
    } finally {
      await _storage.clearSession();
    }
  }

  Future<void> forgotPassword(String email) async {
    await _api.forgotPassword(email: email.trim());
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await _api.resetPassword(token: token.trim(), password: password);
  }

  Future<String?> getRememberedIdentifier() =>
      _storage.getRememberedIdentifier();

  Future<void> saveRememberedIdentifier(String identifier) =>
      _storage.saveRememberedIdentifier(identifier.trim());

  Future<void> clearRememberedIdentifier() =>
      _storage.clearRememberedIdentifier();

  Future<void> clearStoredSession() => _storage.clearSession();

  Future<String> saveCustomBaseUrl(String rawUrl) async {
    final normalized = ApiConstants.normalizeBaseUrl(rawUrl);
    await _storage.saveCustomBaseUrl(normalized);
    return normalized;
  }

  Future<void> clearCustomBaseUrl() => _storage.clearCustomBaseUrl();
}
