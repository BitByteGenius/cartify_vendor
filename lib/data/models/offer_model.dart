double _oDouble(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? fallback;
}

class ProductOfferModel {
  const ProductOfferModel({
    required this.productId,
    required this.title,
    required this.mrp,
    required this.salePrice,
    this.thumbnail = '',
    this.discountType = 'percentage',
    this.discountValue = 0,
    this.startDate,
    this.endDate,
    this.isActive = false,
  });

  final String productId;
  final String title;
  final double mrp;
  final double salePrice;
  final String thumbnail;
  final String discountType;
  final double discountValue;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;

  bool get hasConfiguredDiscount => discountValue > 0;

  double get effectivePrice =>
      (salePrice > 0 && salePrice < mrp) ? salePrice : mrp;

  factory ProductOfferModel.fromJson(Map<String, dynamic> json) {
    final config = json['discountConfig'] is Map
        ? Map<String, dynamic>.from(json['discountConfig'] as Map)
        : const <String, dynamic>{};

    final mrp = _oDouble(json['Price'] ?? json['price']);
    final salePrice = _oDouble(json['SalePrice'] ?? json['salePrice']);
    final fallbackDiscount =
        (salePrice > 0 && salePrice < mrp && mrp > 0)
            ? (((mrp - salePrice) / mrp) * 100).roundToDouble()
            : 0.0;

    return ProductOfferModel(
      productId: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['Title'] ?? json['title'] ?? '').toString(),
      mrp: mrp,
      salePrice: salePrice,
      thumbnail: (json['Thumbnail'] ?? json['thumbnail'] ?? '').toString(),
      discountType: (config['discountType'] ?? 'percentage').toString(),
      discountValue: config.isNotEmpty
          ? _oDouble(config['discountValue'])
          : fallbackDiscount,
      startDate: config['startDate'] != null
          ? DateTime.tryParse(config['startDate'].toString())
          : null,
      endDate: config['endDate'] != null
          ? DateTime.tryParse(config['endDate'].toString())
          : null,
      isActive: config.isNotEmpty
          ? (config['isActive'] is bool ? config['isActive'] as bool : false)
          : (salePrice > 0 && salePrice < mrp),
    );
  }
}
