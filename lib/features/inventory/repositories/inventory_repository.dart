import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/data/models/inventory_model.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/data/providers/inventory_api_provider.dart';

class InventoryRepository {
  InventoryRepository({required this._api});

  final InventoryApiProvider _api;

  Future<InventoryPageResult> fetchInventory({
    int page = 1,
    int limit = 20,
    String filter = 'all',
    String? search,
  }) async {
    final response = await _api.getInventory(
      page: page,
      limit: limit,
      filter: filter,
      search: search,
    );

    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Invalid inventory response.');
    }

    final data = Map<String, dynamic>.from(body['data'] as Map);
    final rawItems = data['items'] is List ? data['items'] as List : const [];
    final items = rawItems
        .map(
          (item) => VendorProductModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    final summaryMap = data['summary'] is Map
        ? Map<String, dynamic>.from(data['summary'] as Map)
        : const <String, dynamic>{};

    final pagination = body['pagination'] is Map
        ? Map<String, dynamic>.from(body['pagination'] as Map)
        : const <String, dynamic>{};

    return InventoryPageResult(
      items: items,
      summary: InventorySummaryModel.fromJson(summaryMap),
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
      page: (pagination['page'] as num?)?.toInt() ?? page,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }

  Future<VendorProductModel> adjustStock({
    required String productId,
    required String mode,
    int? stock,
    int? delta,
    required String type,
    String reason = '',
    String note = '',
  }) async {
    final response = await _api.adjustStock(
      productId: productId,
      mode: mode,
      stock: stock,
      delta: delta,
      type: type,
      reason: reason,
      note: note,
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const ApiException(message: 'Failed to update stock.');
    }
    final data = Map<String, dynamic>.from(body['data'] as Map);
    final rawProduct = data['product'];
    if (rawProduct is! Map) {
      throw const ApiException(message: 'Updated product missing.');
    }
    return VendorProductModel.fromJson(Map<String, dynamic>.from(rawProduct));
  }

  Future<StockHistoryPageResult> fetchStockHistory({
    String? productId,
    int page = 1,
    int limit = 25,
  }) async {
    final response = await _api.getStockHistory(
      productId: productId,
      page: page,
      limit: limit,
    );
    final body = response.data;
    if (body is! Map || body['data'] is! List) {
      throw const ApiException(message: 'Invalid stock history response.');
    }

    final items = (body['data'] as List)
        .map(
          (item) => StockMovementModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    final pagination = body['pagination'] is Map
        ? Map<String, dynamic>.from(body['pagination'] as Map)
        : const <String, dynamic>{};

    return StockHistoryPageResult(
      items: items,
      total: (pagination['total'] as num?)?.toInt() ?? items.length,
      page: (pagination['page'] as num?)?.toInt() ?? page,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
