import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/data/models/dashboard_model.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/providers/dashboard_api_provider.dart';
import 'package:vendor_cartify/features/dashboard/controllers/dashboard_controller.dart';
import 'package:vendor_cartify/features/dashboard/repositories/dashboard_repository.dart';
import 'package:vendor_cartify/features/dashboard/screens/dashboard_screen.dart';

import 'widget_test.dart';

Map<String, dynamic> get _sampleDashboardJson => {
      'city': sampleVendorPayload['assignedCity'],
      'stats': {
        'todayRevenue': 1450,
        'todayOrders': 4,
        'totalOrders': 28,
        'pendingOrders': 6,
        'completedOrders': 20,
        'totalProducts': 18,
        'lowStockProducts': 3,
        'outOfStockProducts': 1,
      },
      'salesOverview': {
        'daily': 1450,
        'weekly': 6800,
        'monthly': 24500,
        'yearly': 142000,
        'dailySeries': [
          {'date': '2026-12-05', 'label': 'Sat', 'revenue': 500, 'orders': 1},
          {'date': '2026-12-06', 'label': 'Sun', 'revenue': 800, 'orders': 2},
          {'date': '2026-12-07', 'label': 'Mon', 'revenue': 950, 'orders': 3},
          {'date': '2026-12-08', 'label': 'Tue', 'revenue': 1100, 'orders': 3},
          {'date': '2026-12-09', 'label': 'Wed', 'revenue': 900, 'orders': 2},
          {'date': '2026-12-10', 'label': 'Thu', 'revenue': 1100, 'orders': 3},
          {'date': '2026-12-11', 'label': 'Fri', 'revenue': 1450, 'orders': 4},
        ],
      },
      'orderOverview': {
        'newOrders': 2,
        'accepted': 1,
        'processing': 2,
        'readyForDispatch': 1,
        'outForDelivery': 0,
        'delivered': 20,
        'cancelled': 2,
        'returned': 0,
      },
      'revenueAnalytics': {
        'commissionRate': 10,
        'totalRevenue': 142000,
        'commissionAmount': 14200,
        'netEarnings': 127800,
        'pendingPayments': 4300,
        'availableBalance': 19200,
      },
    };

void main() {
  tearDown(Get.reset);

  test('DashboardSummaryModel parses backend payload accurately', () {
    final model = DashboardSummaryModel.fromJson(_sampleDashboardJson);
    expect(model.city?.name, 'Mumbai');
    expect(model.stats.todayRevenue, 1450);
    expect(model.stats.lowStockProducts, 3);
    expect(model.salesOverview.dailySeries.length, 7);
    expect(model.orderOverview.readyForDispatch, 1);
    expect(model.revenueAnalytics.availableBalance, 19200);
  });

  testWidgets(
    'DashboardScreen loads live API data, switches sales periods, and handles retry on error',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));
      var failFirst = true;

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/dashboard') {
          if (failFirst) {
            return jsonResponseBody(
              {'success': false, 'message': 'Server busy'},
              503,
            );
          }
          return jsonResponseBody(
            {'success': true, 'data': _sampleDashboardJson},
            200,
          );
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      final repo = DashboardRepository(
        api: DashboardApiProvider(network: NetworkService(client: client)),
      );
      Get.put(repo);

      int? selectedTab;
      final vendor = VendorUserModel.fromJson(sampleVendorPayload);

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: DashboardScreen(
              vendor: vendor,
              onSelectTab: (idx) => selectedTab = idx,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Error state renders with Retry
      expect(find.text('Dashboard Unavailable'), findsOneWidget);
      expect(find.text('Server busy'), findsOneWidget);

      failFirst = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      // Top KPIs & sections render
      expect(find.text("Today's Revenue"), findsOneWidget);
      expect(find.text('Low Stock Products'), findsOneWidget);
      expect(find.text('Sales Overview'), findsOneWidget);
      expect(find.text('Order Overview'), findsOneWidget);
      expect(find.text('Revenue Analytics'), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);

      // Switch sales period to Monthly
      await tester.ensureVisible(find.text('Monthly'));
      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.text('This Month Sales'), findsOneWidget);

      // Quick Action navigates to Orders tab (index 2)
      await tester.ensureVisible(find.text('View Orders'));
      await tester.tap(find.text('View Orders'));
      await tester.pumpAndSettle();
      expect(selectedTab, 2);

      expect(
        Get.find<DashboardController>().activePeriodAmount,
        24500,
      );
    },
  );
}
