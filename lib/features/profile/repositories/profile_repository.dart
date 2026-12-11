import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/providers/profile_api_provider.dart';

class ProfileRepository {
  ProfileRepository({
    required this._api,
    required this._storage,
  });

  final ProfileApiProvider _api;
  final SecureStorageService _storage;

  Future<VendorUserModel> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? businessName,
    String? businessAddress,
    NotificationPreferencesModel? notificationPreferences,
  }) async {
    final payload = <String, dynamic>{
      'firstName': ?firstName,
      'lastName': ?lastName,
      'phoneNumber': ?phoneNumber,
      'businessName': ?businessName,
      'businessAddress': ?businessAddress,
      if (notificationPreferences != null)
        'notificationPreferences': notificationPreferences.toJson(),
    };

    final response = await _api.updateProfile(payload);
    return _extractAndSaveUser(response.data);
  }

  Future<VendorUserModel> uploadLogo(String filePath) async {
    final response = await _api.uploadBusinessLogo(filePath);
    return _extractAndSaveUser(response.data);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<VendorUserModel> _extractAndSaveUser(dynamic body) async {
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid profile response.');
    }
    final data = Map<String, dynamic>.from(body['data'] as Map);
    final rawUser = data['user'];
    if (rawUser is! Map) {
      throw const ApiException(message: 'Updated user missing.');
    }
    final user = VendorUserModel.fromJson(Map<String, dynamic>.from(rawUser));
    await _storage.saveUserMap(user.toJson());
    return user;
  }
}
