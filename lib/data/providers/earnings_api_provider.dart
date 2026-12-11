import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class EarningsApiProvider {
  EarningsApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getEarnings({String period = 'all'}) {
    return _network.get(
      ApiConstants.vendorEarnings,
      queryParameters: {'period': period},
    );
  }

  Future<Response<dynamic>> getEarningsReport({String period = 'all'}) {
    return _network.get(
      ApiConstants.vendorEarningsReport,
      queryParameters: {'period': period},
    );
  }
}
