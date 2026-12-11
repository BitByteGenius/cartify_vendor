import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class AnalyticsApiProvider {
  AnalyticsApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getAnalytics({
    required String preset,
    String? from,
    String? to,
  }) {
    return _network.get(
      ApiConstants.vendorAnalytics,
      queryParameters: {
        'preset': preset,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      },
    );
  }
}
