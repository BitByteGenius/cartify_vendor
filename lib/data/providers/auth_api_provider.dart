import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class AuthApiProvider {
  AuthApiProvider({required NetworkService network}) : this._network = network;

  final NetworkService _network;

  Future<Response<dynamic>> login({
    required String identifier,
    required String password,
  }) {
    return _network.post(
      ApiConstants.vendorLogin,
      data: {
        'identifier': identifier,
        'password': password,
      },
    );
  }

  Future<Response<dynamic>> fetchSession() {
    return _network.get(ApiConstants.vendorMe);
  }

  Future<Response<dynamic>> logout() {
    return _network.post(ApiConstants.vendorLogout, data: {});
  }

  Future<Response<dynamic>> forgotPassword({required String email}) {
    return _network.post(
      ApiConstants.vendorForgotPassword,
      data: {'email': email},
    );
  }

  Future<Response<dynamic>> resetPassword({
    required String token,
    required String password,
  }) {
    return _network.patch(
      ApiConstants.vendorResetPassword(token),
      data: {'password': password},
    );
  }
}
