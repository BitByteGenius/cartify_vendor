double _aDouble(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? fallback;
}

int _aInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? fallback;
}

Map<String, dynamic> _aMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return Map<String, dynamic>.from(v);
  return const {};
}

class AnalyticsChartPointModel {
  const AnalyticsChartPointModel({
    required this.date,
    required this.label,
    required this.revenue,
    required this.orders,
  });

  final String date;
  final String label;
  final double revenue;
  final int orders;

  factory AnalyticsChartPointModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsChartPointModel(
      date: (json['date'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      revenue: _aDouble(json['revenue']),
      orders: _aInt(json['orders']),
    );
  }
}

class OrderPerformanceModel {
  const OrderPerformanceModel({
    this.totalOrders = 0,
    this.deliveredOrders = 0,
    this.pendingOrders = 0,
    this.cancelledOrders = 0,
    this.returnedOrders = 0,
    this.fulfillmentRate = 0,
    this.cancellationRate = 0,
    this.averageOrderValue = 0,
  });

  final int totalOrders;
  final int deliveredOrders;
  final int pendingOrders;
  final int cancelledOrders;
  final int returnedOrders;
  final double fulfillmentRate;
  final double cancellationRate;
  final double averageOrderValue;

  factory OrderPerformanceModel.fromJson(Map<String, dynamic> json) {
    return OrderPerformanceModel(
      totalOrders: _aInt(json['totalOrders']),
      deliveredOrders: _aInt(json['deliveredOrders']),
      pendingOrders: _aInt(json['pendingOrders']),
      cancelledOrders: _aInt(json['cancelledOrders']),
      returnedOrders: _aInt(json['returnedOrders']),
      fulfillmentRate: _aDouble(json['fulfillmentRate']),
      cancellationRate: _aDouble(json['cancellationRate']),
      averageOrderValue: _aDouble(json['averageOrderValue']),
    );
  }
}

class BestSellingProductModel {
  const BestSellingProductModel({
    required this.productId,
    required this.title,
    required this.unitsSold,
    required this.revenue,
  });

  final String productId;
  final String title;
  final int unitsSold;
  final double revenue;

  factory BestSellingProductModel.fromJson(Map<String, dynamic> json) {
    return BestSellingProductModel(
      productId: (json['productId'] ?? '').toString(),
      title: (json['title'] ?? 'Product').toString(),
      unitsSold: _aInt(json['unitsSold']),
      revenue: _aDouble(json['revenue']),
    );
  }
}

class CategorySalesModel {
  const CategorySalesModel({
    required this.categoryId,
    required this.categoryName,
    required this.unitsSold,
    required this.revenue,
    required this.percentage,
  });

  final String categoryId;
  final String categoryName;
  final int unitsSold;
  final double revenue;
  final double percentage;

  factory CategorySalesModel.fromJson(Map<String, dynamic> json) {
    return CategorySalesModel(
      categoryId: (json['categoryId'] ?? '').toString(),
      categoryName: (json['categoryName'] ?? 'Other').toString(),
      unitsSold: _aInt(json['unitsSold']),
      revenue: _aDouble(json['revenue']),
      percentage: _aDouble(json['percentage']),
    );
  }
}

class VendorAnalyticsModel {
  const VendorAnalyticsModel({
    required this.totalRevenue,
    required this.dailySalesChart,
    required this.weeklyRevenueChart,
    required this.monthlyRevenueChart,
    required this.orderPerformance,
    required this.bestSellingProducts,
    required this.categorySales,
  });

  final double totalRevenue;
  final List<AnalyticsChartPointModel> dailySalesChart;
  final List<AnalyticsChartPointModel> weeklyRevenueChart;
  final List<AnalyticsChartPointModel> monthlyRevenueChart;
  final OrderPerformanceModel orderPerformance;
  final List<BestSellingProductModel> bestSellingProducts;
  final List<CategorySalesModel> categorySales;

  factory VendorAnalyticsModel.fromJson(Map<String, dynamic> json) {
    List<AnalyticsChartPointModel> parsePoints(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .map((e) => AnalyticsChartPointModel.fromJson(_aMap(e)))
          .toList();
    }

    final rawBest = json['bestSellingProducts'] is List
        ? json['bestSellingProducts'] as List
        : const [];
    final rawCats =
        json['categorySales'] is List ? json['categorySales'] as List : const [];

    return VendorAnalyticsModel(
      totalRevenue: _aDouble(json['totalRevenue']),
      dailySalesChart: parsePoints(json['dailySalesChart']),
      weeklyRevenueChart: parsePoints(json['weeklyRevenueChart']),
      monthlyRevenueChart: parsePoints(json['monthlyRevenueChart']),
      orderPerformance:
          OrderPerformanceModel.fromJson(_aMap(json['orderPerformance'])),
      bestSellingProducts: rawBest
          .map((e) => BestSellingProductModel.fromJson(_aMap(e)))
          .toList(),
      categorySales:
          rawCats.map((e) => CategorySalesModel.fromJson(_aMap(e))).toList(),
    );
  }
}
