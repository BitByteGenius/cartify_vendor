import 'package:dio/dio.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/network/network_service.dart';

class InventoryApiProvider {
  InventoryApiProvider({required this._network});

  final NetworkService _network;

  Future<Response<dynamic>> getInventory({
    int page = 1,
    int limit = 20,
    String filter = 'all',
    String? search,
  }) {
    return _network.get(
      ApiConstants.vendorInventory,
      queryParameters: {
        'page': page,
        'limit': limit,
        'filter': filter,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
  }

  Future<Response<dynamic>> adjustStock({
    required String productId,
    required String mode,
    int? stock,
    int? delta,
    required String type,
    String reason = '',
    String note = '',
  }) {
    return _network.patch(
      ApiConstants.vendorInventoryAdjust(productId),
      data: {
        'mode': mode,
        'stock': ?stock,
        'delta': ?delta,
        'type': type,
        'reason': reason,
        'note': note,
      },
    );
  }

  Future<Response<dynamic>> getStockHistory({
    String? productId,
    int page = 1,
    int limit = 25,
  }) {
    final path = (productId != null && productId.isNotEmpty)
        ? ApiConstants.vendorProductInventoryHistory(productId)
        : ApiConstants.vendorInventoryHistory;

    return _network.get(
      path,
      queryParameters: {'page': page, 'limit': limit},
    );
  }
}
