import 'package:vendor_cartify/data/models/city_model.dart';

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? 0}') ?? 0.0;
}

int _toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? 0}') ?? 0;
}

Map<String, dynamic> _asMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return const {};
}

class DashboardStatsModel {
  const DashboardStatsModel({
    required this.todayRevenue,
    required this.todayOrders,
    required this.totalOrders,
    required this.pendingOrders,
    required this.completedOrders,
    required this.totalProducts,
    required this.lowStockProducts,
    required this.outOfStockProducts,
  });

  final double todayRevenue;
  final int todayOrders;
  final int totalOrders;
  final int pendingOrders;
  final int completedOrders;
  final int totalProducts;
  final int lowStockProducts;
  final int outOfStockProducts;

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      todayRevenue: _toDouble(json['todayRevenue']),
      todayOrders: _toInt(json['todayOrders']),
      totalOrders: _toInt(json['totalOrders']),
      pendingOrders: _toInt(json['pendingOrders']),
      completedOrders: _toInt(json['completedOrders']),
      totalProducts: _toInt(json['totalProducts']),
      lowStockProducts: _toInt(json['lowStockProducts']),
      outOfStockProducts: _toInt(json['outOfStockProducts']),
    );
  }
}

class DailySalesPointModel {
  const DailySalesPointModel({
    required this.date,
    required this.label,
    required this.revenue,
    required this.orders,
  });

  final String date;
  final String label;
  final double revenue;
  final int orders;

  factory DailySalesPointModel.fromJson(Map<String, dynamic> json) {
    return DailySalesPointModel(
      date: (json['date'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      revenue: _toDouble(json['revenue']),
      orders: _toInt(json['orders']),
    );
  }
}

class SalesOverviewModel {
  const SalesOverviewModel({
    required this.daily,
    required this.weekly,
    required this.monthly,
    required this.yearly,
    required this.dailySeries,
  });

  final double daily;
  final double weekly;
  final double monthly;
  final double yearly;
  final List<DailySalesPointModel> dailySeries;

  factory SalesOverviewModel.fromJson(Map<String, dynamic> json) {
    final rawSeries = json['dailySeries'];
    final series = rawSeries is List
        ? rawSeries
            .map((item) => DailySalesPointModel.fromJson(_asMap(item)))
            .toList()
        : <DailySalesPointModel>[];

    return SalesOverviewModel(
      daily: _toDouble(json['daily']),
      weekly: _toDouble(json['weekly']),
      monthly: _toDouble(json['monthly']),
      yearly: _toDouble(json['yearly']),
      dailySeries: series,
    );
  }
}

class OrderOverviewModel {
  const OrderOverviewModel({
    required this.newOrders,
    required this.accepted,
    required this.processing,
    required this.readyForDispatch,
    required this.outForDelivery,
    required this.delivered,
    required this.cancelled,
    required this.returned,
  });

  final int newOrders;
  final int accepted;
  final int processing;
  final int readyForDispatch;
  final int outForDelivery;
  final int delivered;
  final int cancelled;
  final int returned;

  factory OrderOverviewModel.fromJson(Map<String, dynamic> json) {
    return OrderOverviewModel(
      newOrders: _toInt(json['newOrders']),
      accepted: _toInt(json['accepted']),
      processing: _toInt(json['processing']),
      readyForDispatch: _toInt(json['readyForDispatch']),
      outForDelivery: _toInt(json['outForDelivery']),
      delivered: _toInt(json['delivered']),
      cancelled: _toInt(json['cancelled']),
      returned: _toInt(json['returned']),
    );
  }
}

class RevenueAnalyticsModel {
  const RevenueAnalyticsModel({
    required this.commissionRate,
    required this.totalRevenue,
    required this.commissionAmount,
    required this.netEarnings,
    required this.pendingPayments,
    required this.availableBalance,
  });

  final double commissionRate;
  final double totalRevenue;
  final double commissionAmount;
  final double netEarnings;
  final double pendingPayments;
  final double availableBalance;

  factory RevenueAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return RevenueAnalyticsModel(
      commissionRate: _toDouble(json['commissionRate']),
      totalRevenue: _toDouble(json['totalRevenue']),
      commissionAmount: _toDouble(json['commissionAmount']),
      netEarnings: _toDouble(json['netEarnings']),
      pendingPayments: _toDouble(json['pendingPayments']),
      availableBalance: _toDouble(json['availableBalance']),
    );
  }
}

class DashboardSummaryModel {
  const DashboardSummaryModel({
    this.city,
    required this.stats,
    required this.salesOverview,
    required this.orderOverview,
    required this.revenueAnalytics,
  });

  final CityModel? city;
  final DashboardStatsModel stats;
  final SalesOverviewModel salesOverview;
  final OrderOverviewModel orderOverview;
  final RevenueAnalyticsModel revenueAnalytics;

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final cityJson = _asMap(json['city']);
    return DashboardSummaryModel(
      city: cityJson.isNotEmpty ? CityModel.fromJson(cityJson) : null,
      stats: DashboardStatsModel.fromJson(_asMap(json['stats'])),
      salesOverview: SalesOverviewModel.fromJson(_asMap(json['salesOverview'])),
      orderOverview: OrderOverviewModel.fromJson(_asMap(json['orderOverview'])),
      revenueAnalytics:
          RevenueAnalyticsModel.fromJson(_asMap(json['revenueAnalytics'])),
    );
  }
}
