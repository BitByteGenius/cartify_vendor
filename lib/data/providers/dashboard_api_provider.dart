import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class DashboardApiProvider {
  DashboardApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getDashboard() {
    return _network.get(ApiConstants.vendorDashboard);
  }
}
