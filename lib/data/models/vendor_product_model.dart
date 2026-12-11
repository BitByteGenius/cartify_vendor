double _numToDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? ''}') ?? fallback;
}

int _numToInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}') ?? fallback;
}

class VendorProductModel {
  const VendorProductModel({
    required this.id,
    required this.title,
    required this.mrp,
    required this.stock,
    required this.thumbnail,
    this.sku = '',
    this.description = '',
    this.salePrice = 0,
    this.images = const [],
    this.categoryId = '',
    this.subcategoryId = '',
    this.unit = 'piece',
    this.lowStockThreshold = 10,
    this.isActive = true,
    this.isFeatured = false,
  });

  final String id;
  final String sku;
  final String title;
  final String description;
  final double mrp;
  final double salePrice;
  final int stock;
  final String thumbnail;
  final List<String> images;
  final String categoryId;
  final String subcategoryId;
  final String unit;
  final int lowStockThreshold;
  final bool isActive;
  final bool isFeatured;

  double get effectiveSellingPrice =>
      (salePrice > 0 && salePrice < mrp) ? salePrice : mrp;

  bool get hasDiscount => mrp > 0 && salePrice > 0 && salePrice < mrp;

  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((mrp - salePrice) / mrp) * 100).round();
  }

  bool get isOutOfStock => stock <= 0;
  bool get isLowStock => stock > 0 && stock <= lowStockThreshold;

  VendorProductModel copyWith({
    String? id,
    String? sku,
    String? title,
    String? description,
    double? mrp,
    double? salePrice,
    int? stock,
    String? thumbnail,
    List<String>? images,
    String? categoryId,
    String? subcategoryId,
    String? unit,
    int? lowStockThreshold,
    bool? isActive,
    bool? isFeatured,
  }) {
    return VendorProductModel(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      title: title ?? this.title,
      description: description ?? this.description,
      mrp: mrp ?? this.mrp,
      salePrice: salePrice ?? this.salePrice,
      stock: stock ?? this.stock,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
      categoryId: categoryId ?? this.categoryId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      unit: unit ?? this.unit,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  factory VendorProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['Images'] ?? json['images'];
    final imageList = rawImages is List
        ? rawImages.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    final thumb = (json['Thumbnail'] ?? json['thumbnail'] ?? '').toString();
    if (thumb.isNotEmpty && !imageList.contains(thumb)) {
      imageList.insert(0, thumb);
    }

    return VendorProductModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      sku: (json['SKU'] ?? json['sku'] ?? '').toString(),
      title: (json['Title'] ?? json['title'] ?? '').toString(),
      description: (json['Description'] ?? json['description'] ?? '').toString(),
      mrp: _numToDouble(json['Price'] ?? json['price']),
      salePrice: _numToDouble(json['SalePrice'] ?? json['salePrice']),
      stock: _numToInt(json['Stock'] ?? json['stock']),
      thumbnail: thumb.isNotEmpty
          ? thumb
          : (imageList.isNotEmpty ? imageList.first : ''),
      images: imageList,
      categoryId: (json['CategoryId'] ?? json['categoryId'] ?? '').toString(),
      subcategoryId:
          (json['SubcategoryId'] ?? json['subcategoryId'] ?? '').toString(),
      unit: (json['unit'] ?? json['Unit'] ?? 'piece').toString(),
      lowStockThreshold: _numToInt(json['lowStockThreshold'], 10),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
      isFeatured:
          (json['IsFeatured'] ?? json['isFeatured']) is bool
              ? (json['IsFeatured'] ?? json['isFeatured']) as bool
              : false,
    );
  }

  Map<String, dynamic> toPayloadJson() {
    return {
      'SKU': sku,
      'Title': title,
      'Description': description,
      'Price': mrp,
      'SalePrice': salePrice,
      'Stock': stock,
      'Thumbnail': thumbnail,
      'Images': images,
      'CategoryId': categoryId,
      'SubcategoryId': subcategoryId,
      'unit': unit,
      'lowStockThreshold': lowStockThreshold,
      'isActive': isActive,
      'IsFeatured': isFeatured,
      'ProductType': 'ProductType.single',
    };
  }
}

class PaginatedProductsResult {
  const PaginatedProductsResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  final List<VendorProductModel> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
