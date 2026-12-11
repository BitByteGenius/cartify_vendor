import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';
import 'package:vendor_cartify/data/providers/order_api_provider.dart';

class OrderRepository {
  OrderRepository({required this._api});

  final OrderApiProvider _api;

  Future<PaginatedOrdersResult> fetchOrders({
    int page = 1,
    int limit = 20,
    String status = 'all',
    String? search,
  }) async {
    final response = await _api.getOrders(
      page: page,
      limit: limit,
      status: status,
      search: search,
    );
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw const ApiException(message: 'Invalid orders response.');
    }

    final items = (body['data'] as List)
        .map(
          (item) => VendorOrderModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    final pagination = body['pagination'] is Map
        ? Map<String, dynamic>.from(body['pagination'] as Map)
        : const <String, dynamic>{};

    return PaginatedOrdersResult(
      items: items,
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
      page: (pagination['page'] as num?)?.toInt() ?? page,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  Future<VendorOrderModel> fetchOrderDetails(String id) async {
    final response = await _api.getOrderById(id);
    return _parseSingleOrder(response.data);
  }

  Future<VendorOrderModel> acceptOrder(String id) async {
    final response = await _api.acceptOrder(id);
    return _parseSingleOrder(response.data);
  }

  Future<VendorOrderModel> rejectOrder(String id, String reason) async {
    final response = await _api.rejectOrder(id, reason);
    return _parseSingleOrder(response.data);
  }

  Future<VendorOrderModel> updateStatus(
    String id,
    String status, {
    String note = '',
  }) async {
    final response = await _api.updateOrderStatus(id, status, note: note);
    return _parseSingleOrder(response.data);
  }

  Future<OrderInvoiceModel> fetchInvoice(String id) async {
    final response = await _api.getInvoice(id);
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Failed to load order invoice.');
    }
    return OrderInvoiceModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  VendorOrderModel _parseSingleOrder(dynamic body) {
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid order payload from server.');
    }
    return VendorOrderModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }
}
