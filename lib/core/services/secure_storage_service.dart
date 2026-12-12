import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class KeyValueSecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureStoreAdapter implements KeyValueSecureStore {
  FlutterSecureStoreAdapter({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class SecureStorageService {
  SecureStorageService({KeyValueSecureStore? store})
      : _store = store ?? FlutterSecureStoreAdapter();

  final KeyValueSecureStore _store;

  static const String _tokenKey = 'vendor_jwt_token';
  static const String _refreshTokenKey = 'vendor_refresh_token';
  static const String _userKey = 'vendor_user_json';
  static const String _rememberedIdentifierKey = 'vendor_remembered_identifier';
  static const String _customBaseUrlKey = 'vendor_api_base_url';

  Future<void> saveToken(String token) => _store.write(_tokenKey, token);

  Future<String?> getToken() => _store.read(_tokenKey);

  Future<void> deleteToken() => _store.delete(_tokenKey);

  Future<void> saveRefreshToken(String refreshToken) =>
      _store.write(_refreshTokenKey, refreshToken);

  Future<String?> getRefreshToken() => _store.read(_refreshTokenKey);

  Future<void> deleteRefreshToken() => _store.delete(_refreshTokenKey);

  Future<void> saveUserMap(Map<String, dynamic> userJson) =>
      _store.write(_userKey, jsonEncode(userJson));

  Future<Map<String, dynamic>?> getUserMap() async {
    final raw = await _store.read(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRememberedIdentifier(String identifier) =>
      _store.write(_rememberedIdentifierKey, identifier);

  Future<String?> getRememberedIdentifier() =>
      _store.read(_rememberedIdentifierKey);

  Future<void> clearRememberedIdentifier() =>
      _store.delete(_rememberedIdentifierKey);

  Future<void> saveCustomBaseUrl(String baseUrl) =>
      _store.write(_customBaseUrlKey, baseUrl);

  Future<String?> getCustomBaseUrl() => _store.read(_customBaseUrlKey);

  Future<void> clearCustomBaseUrl() => _store.delete(_customBaseUrlKey);

  Future<void> clearSession() async {
    await _store.delete(_tokenKey);
    await _store.delete(_refreshTokenKey);
    await _store.delete(_userKey);
  }
}
