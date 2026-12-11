import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class ProfileApiProvider {
  ProfileApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> updateProfile(Map<String, dynamic> payload) {
    return _network.put(ApiConstants.vendorProfile, data: payload);
  }

  Future<Response<dynamic>> uploadBusinessLogo(String filePath) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
    });
    return _network.post(ApiConstants.vendorProfileLogo, data: formData);
  }

  Future<Response<dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _network.patch(
      ApiConstants.vendorChangePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}
