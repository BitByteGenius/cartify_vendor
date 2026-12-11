import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class OrderApiProvider {
  OrderApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getOrders({
    int page = 1,
    int limit = 20,
    String status = 'all',
    String? search,
  }) {
    return _network.get(
      ApiConstants.vendorOrders,
      queryParameters: {
        'page': page,
        'limit': limit,
        'status': status,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
  }

  Future<Response<dynamic>> getOrderById(String id) {
    return _network.get(ApiConstants.vendorOrderById(id));
  }

  Future<Response<dynamic>> acceptOrder(String id) {
    return _network.patch(ApiConstants.vendorOrderAccept(id), data: {});
  }

  Future<Response<dynamic>> rejectOrder(String id, String reason) {
    return _network.patch(
      ApiConstants.vendorOrderReject(id),
      data: {'reason': reason},
    );
  }

  Future<Response<dynamic>> updateOrderStatus(
    String id,
    String status, {
    String note = '',
  }) {
    return _network.patch(
      ApiConstants.vendorOrderStatus(id),
      data: {'status': status, if (note.isNotEmpty) 'note': note},
    );
  }

  Future<Response<dynamic>> getInvoice(String id) {
    return _network.get(ApiConstants.vendorOrderInvoice(id));
  }
}
