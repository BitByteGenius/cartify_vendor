import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class CategoryApiProvider {
  CategoryApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getApprovedCategories() {
    return _network.get(ApiConstants.vendorCategories);
  }
}
