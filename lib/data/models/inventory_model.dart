import 'package:vendor_cartify/data/models/vendor_product_model.dart';

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? fallback;
}

class InventorySummaryModel {
  const InventorySummaryModel({
    this.totalProducts = 0,
    this.inStockCount = 0,
    this.lowStockCount = 0,
    this.outOfStockCount = 0,
  });

  final int totalProducts;
  final int inStockCount;
  final int lowStockCount;
  final int outOfStockCount;

  factory InventorySummaryModel.fromJson(Map<String, dynamic> json) {
    return InventorySummaryModel(
      totalProducts: _asInt(json['totalProducts']),
      inStockCount: _asInt(json['inStockCount']),
      lowStockCount: _asInt(json['lowStockCount']),
      outOfStockCount: _asInt(json['outOfStockCount']),
    );
  }
}

class StockMovementModel {
  const StockMovementModel({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.type,
    required this.quantityChange,
    required this.previousStock,
    required this.newStock,
    this.sku = '',
    this.reason = '',
    this.note = '',
    this.actorRole = 'vendor',
    this.createdAt,
  });

  final String id;
  final String productId;
  final String productTitle;
  final String sku;
  final String type;
  final int quantityChange;
  final int previousStock;
  final int newStock;
  final String reason;
  final String note;
  final String actorRole;
  final DateTime? createdAt;

  String get displayType {
    switch (type) {
      case 'restock':
        return 'Restock';
      case 'manual_set':
        return 'Manual Set';
      case 'adjustment':
        return 'Adjustment';
      case 'damaged':
        return 'Damaged';
      case 'expired':
        return 'Expired';
      case 'order_placed':
        return 'Order Placed';
      case 'order_cancelled':
        return 'Order Cancelled';
      case 'order_returned':
        return 'Order Returned';
      default:
        return type;
    }
  }

  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    return StockMovementModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      productId: (json['productId'] ?? '').toString(),
      productTitle: (json['productTitle'] ?? '').toString(),
      sku: (json['sku'] ?? '').toString(),
      type: (json['type'] ?? 'adjustment').toString(),
      quantityChange: _asInt(json['quantityChange']),
      previousStock: _asInt(json['previousStock']),
      newStock: _asInt(json['newStock']),
      reason: (json['reason'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      actorRole: (json['actorRole'] ?? 'vendor').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class InventoryPageResult {
  const InventoryPageResult({
    required this.items,
    required this.summary,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<VendorProductModel> items;
  final InventorySummaryModel summary;
  final int total;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

class StockHistoryPageResult {
  const StockHistoryPageResult({
    required this.items,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<StockMovementModel> items;
  final int total;
  final int page;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
