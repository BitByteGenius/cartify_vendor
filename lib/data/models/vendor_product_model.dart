import 'package:vendor_cartify/core/utils/formatters.dart';

double _numToDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? ''}') ?? fallback;
}

int _numToInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}') ?? fallback;
}

class VendorBrandModel {
  const VendorBrandModel({
    this.id = '',
    required this.name,
    this.image = '',
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String image;
  final bool isFeatured;

  factory VendorBrandModel.fromJson(Map<String, dynamic> json) {
    return VendorBrandModel(
      id: (json['Id'] ?? json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      image: (json['Images'] ?? json['image'] ?? '').toString(),
      isFeatured:
          (json['IsFeatured'] ?? json['isFeatured']) is bool
              ? (json['IsFeatured'] ?? json['isFeatured']) as bool
              : false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'Id': id,
      'Name': name,
      'Images': image,
      'IsFeatured': isFeatured,
    };
  }
}

class VendorProductAttributeModel {
  const VendorProductAttributeModel({
    required this.name,
    this.values = const [],
  });

  final String name;
  final List<String> values;

  factory VendorProductAttributeModel.fromJson(Map<String, dynamic> json) {
    final rawValues = json['Values'] ?? json['values'];
    final vals = rawValues is List
        ? rawValues.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
        : <String>[];
    return VendorProductAttributeModel(
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      values: vals,
    );
  }

  Map<String, dynamic> toJson() => {
        'Name': name,
        'Values': values,
      };
}

class VendorProductVariationModel {
  const VendorProductVariationModel({
    required this.id,
    this.sku = '',
    this.image = '',
    this.description = '',
    required this.price,
    this.salePrice = 0,
    this.stock = 0,
    this.attributeValues = const {},
  });

  final String id;
  final String sku;
  final String image;
  final String description;
  final double price;
  final double salePrice;
  final int stock;
  final Map<String, String> attributeValues;

  double get effectivePrice =>
      (salePrice > 0 && salePrice < price) ? salePrice : price;

  bool get hasDiscount => price > 0 && salePrice > 0 && salePrice < price;

  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((price - salePrice) / price) * 100).round();
  }

  String get attributeSummary =>
      attributeValues.entries.map((e) => '${e.key}: ${e.value}').join(' · ');

  VendorProductVariationModel copyWith({
    String? id,
    String? sku,
    String? image,
    String? description,
    double? price,
    double? salePrice,
    int? stock,
    Map<String, String>? attributeValues,
  }) {
    return VendorProductVariationModel(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      image: image ?? this.image,
      description: description ?? this.description,
      price: price ?? this.price,
      salePrice: salePrice ?? this.salePrice,
      stock: stock ?? this.stock,
      attributeValues: attributeValues ?? this.attributeValues,
    );
  }

  factory VendorProductVariationModel.fromJson(Map<String, dynamic> json) {
    final rawAttrs = json['AttributeValues'] ?? json['attributeValues'];
    final mappedAttrs = <String, String>{};
    if (rawAttrs is Map) {
      rawAttrs.forEach((k, v) {
        final key = k.toString().trim();
        final val = (v ?? '').toString().trim();
        if (key.isNotEmpty && val.isNotEmpty) {
          mappedAttrs[key] = val;
        }
      });
    }

    return VendorProductVariationModel(
      id: (json['Id'] ?? json['id'] ?? '').toString(),
      sku: (json['SKU'] ?? json['sku'] ?? '').toString(),
      image: (json['Image'] ?? json['image'] ?? '').toString(),
      description: (json['Description'] ?? json['description'] ?? '').toString(),
      price: _numToDouble(json['Price'] ?? json['price']),
      salePrice: _numToDouble(json['SalePrice'] ?? json['salePrice']),
      stock: _numToInt(json['Stock'] ?? json['stock']),
      attributeValues: mappedAttrs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'SKU': sku,
      'Image': image,
      'Description': description,
      'Price': price,
      'SalePrice': salePrice,
      'Stock': stock,
      'AttributeValues': attributeValues,
    };
  }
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
    this.productType = 'ProductType.single',
    this.brand,
    this.productAttributes = const [],
    this.productVariations = const [],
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
  final String productType;
  final VendorBrandModel? brand;
  final List<VendorProductAttributeModel> productAttributes;
  final List<VendorProductVariationModel> productVariations;

  bool get isVariableProduct =>
      productType == 'ProductType.variable' ||
      productType == 'variable' ||
      productVariations.isNotEmpty;

  int get effectiveTotalStock {
    if (isVariableProduct && productVariations.isNotEmpty) {
      return productVariations.fold(0, (sum, v) => sum + v.stock);
    }
    return stock;
  }

  double get effectiveSellingPrice =>
      (salePrice > 0 && salePrice < mrp) ? salePrice : mrp;

  double get effectiveMinPrice {
    if (!isVariableProduct || productVariations.isEmpty) {
      return effectiveSellingPrice;
    }
    final prices = productVariations.map((v) => v.effectivePrice).toList()..sort();
    return prices.first;
  }

  double get effectiveMaxPrice {
    if (!isVariableProduct || productVariations.isEmpty) {
      return effectiveSellingPrice;
    }
    final prices = productVariations.map((v) => v.effectivePrice).toList()..sort();
    return prices.last;
  }

  String get priceRangeLabel {
    final min = effectiveMinPrice;
    final max = effectiveMaxPrice;
    if (!isVariableProduct || productVariations.isEmpty || min == max) {
      return AppFormatters.currency(min);
    }
    return '${AppFormatters.currency(min)} - ${AppFormatters.currency(max)}';
  }

  bool get hasDiscount {
    if (isVariableProduct && productVariations.isNotEmpty) {
      return productVariations.any((v) => v.hasDiscount);
    }
    return mrp > 0 && salePrice > 0 && salePrice < mrp;
  }

  int get discountPercentage {
    if (isVariableProduct && productVariations.isNotEmpty) {
      var best = 0;
      for (final v in productVariations) {
        if (v.discountPercentage > best) best = v.discountPercentage;
      }
      if (best > 0) return best;
    }
    if (mrp <= 0 || salePrice <= 0 || salePrice >= mrp) return 0;
    return (((mrp - salePrice) / mrp) * 100).round();
  }

  bool get isOutOfStock => effectiveTotalStock <= 0;
  bool get isLowStock =>
      effectiveTotalStock > 0 && effectiveTotalStock <= lowStockThreshold;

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
    String? productType,
    VendorBrandModel? brand,
    List<VendorProductAttributeModel>? productAttributes,
    List<VendorProductVariationModel>? productVariations,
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
      productType: productType ?? this.productType,
      brand: brand ?? this.brand,
      productAttributes: productAttributes ?? this.productAttributes,
      productVariations: productVariations ?? this.productVariations,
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

    final rawBrand = json['Brand'] ?? json['brand'];
    final parsedBrand = rawBrand is Map
        ? VendorBrandModel.fromJson(Map<String, dynamic>.from(rawBrand))
        : null;

    final rawAttrs = json['ProductAttributes'] ?? json['productAttributes'];
    final parsedAttrs = rawAttrs is List
        ? rawAttrs
            .whereType<Map>()
            .map((e) => VendorProductAttributeModel.fromJson(
                Map<String, dynamic>.from(e)))
            .toList()
        : const <VendorProductAttributeModel>[];

    final rawVars = json['ProductVariations'] ?? json['productVariations'];
    final parsedVars = rawVars is List
        ? rawVars
            .whereType<Map>()
            .map((e) => VendorProductVariationModel.fromJson(
                Map<String, dynamic>.from(e)))
            .toList()
        : const <VendorProductVariationModel>[];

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
      productType:
          (json['ProductType'] ?? json['productType'] ?? 'ProductType.single')
              .toString(),
      brand: parsedBrand != null && parsedBrand.name.isNotEmpty
          ? parsedBrand
          : null,
      productAttributes: parsedAttrs,
      productVariations: parsedVars,
    );
  }

  Map<String, dynamic> toPayloadJson() {
    final variable = isVariableProduct;
    return {
      'SKU': sku,
      'Title': title,
      'Description': description,
      'Price': mrp,
      'SalePrice': salePrice,
      'Stock': effectiveTotalStock,
      'Thumbnail': thumbnail,
      'Images': images,
      'CategoryId': categoryId,
      'SubcategoryId': subcategoryId,
      'unit': unit,
      'lowStockThreshold': lowStockThreshold,
      'isActive': isActive,
      'IsFeatured': isFeatured,
      'ProductType':
          variable ? 'ProductType.variable' : 'ProductType.single',
      if (brand != null && brand!.name.trim().isNotEmpty)
        'Brand': brand!.toJson(),
      'ProductAttributes':
          variable ? productAttributes.map((e) => e.toJson()).toList() : [],
      'ProductVariations':
          variable ? productVariations.map((e) => e.toJson()).toList() : [],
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
