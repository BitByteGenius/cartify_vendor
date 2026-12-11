import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/data/models/analytics_model.dart';
import 'package:vendor_cartify/data/providers/analytics_api_provider.dart';
import 'package:vendor_cartify/data/providers/offer_api_provider.dart';
import 'package:vendor_cartify/features/analytics/repositories/analytics_repository.dart';
import 'package:vendor_cartify/features/analytics/screens/analytics_screen.dart';
import 'package:vendor_cartify/features/offers/repositories/offer_repository.dart';
import 'package:vendor_cartify/features/offers/screens/offers_screen.dart';
import 'package:vendor_cartify/features/offers/widgets/offer_form_sheet.dart';

import 'widget_test.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  test('VendorAnalyticsModel parses charts, best sellers, and category sales', () {
    final model = VendorAnalyticsModel.fromJson({
      'totalRevenue': 6400,
      'dailySalesChart': [
        {'date': '2026-12-10', 'label': 'Thu', 'revenue': 2400, 'orders': 4},
        {'date': '2026-12-11', 'label': 'Fri', 'revenue': 4000, 'orders': 6},
      ],
      'weeklyRevenueChart': [
        {'date': '2026-12-05', 'label': 'W4', 'revenue': 6400, 'orders': 10},
      ],
      'monthlyRevenueChart': [
        {'date': '2026-12', 'label': 'Dec', 'revenue': 6400, 'orders': 10},
      ],
      'orderPerformance': {
        'totalOrders': 12,
        'deliveredOrders': 9,
        'pendingOrders': 2,
        'cancelledOrders': 1,
        'returnedOrders': 0,
        'fulfillmentRate': 75,
        'cancellationRate': 8.33,
        'averageOrderValue': 581.82,
      },
      'bestSellingProducts': [
        {
          'productId': 'p1',
          'title': 'Organic Apples',
          'unitsSold': 18,
          'revenue': 3600,
        },
      ],
      'categorySales': [
        {
          'categoryId': 'c1',
          'categoryName': 'Fruits & Veg',
          'unitsSold': 18,
          'revenue': 3600,
          'percentage': 100,
        },
      ],
    });

    expect(model.totalRevenue, 6400);
    expect(model.orderPerformance.fulfillmentRate, 75);
    expect(model.bestSellingProducts.first.title, 'Organic Apples');
    expect(model.categorySales.first.categoryName, 'Fruits & Veg');
  });

  testWidgets(
    'AnalyticsScreen displays charts, switches presets, and shows category pie chart',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/analytics') {
          return jsonResponseBody({
            'success': true,
            'data': {
              'totalRevenue': 6400,
              'dailySalesChart': [
                {'date': '2026-12-10', 'label': 'Thu', 'revenue': 2400, 'orders': 4},
                {'date': '2026-12-11', 'label': 'Fri', 'revenue': 4000, 'orders': 6},
              ],
              'weeklyRevenueChart': [
                {'date': '2026-12-05', 'label': 'W4', 'revenue': 6400, 'orders': 10},
              ],
              'monthlyRevenueChart': [
                {'date': '2026-12', 'label': 'Dec', 'revenue': 6400, 'orders': 10},
              ],
              'orderPerformance': {
                'totalOrders': 12,
                'deliveredOrders': 9,
                'pendingOrders': 2,
                'cancelledOrders': 1,
                'returnedOrders': 0,
                'fulfillmentRate': 75,
                'cancellationRate': 8.33,
                'averageOrderValue': 582,
              },
              'bestSellingProducts': [
                {
                  'productId': 'p1',
                  'title': 'Organic Apples',
                  'unitsSold': 18,
                  'revenue': 3600,
                },
              ],
              'categorySales': [
                {
                  'categoryId': 'c1',
                  'categoryName': 'Fruits & Veg',
                  'unitsSold': 18,
                  'revenue': 3600,
                  'percentage': 100,
                },
              ],
            },
          }, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      Get.put(
        AnalyticsRepository(
          api: AnalyticsApiProvider(network: NetworkService(client: client)),
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const AnalyticsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Daily Sales Chart'), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.byType(PieChart), findsOneWidget);
      expect(find.text('Organic Apples'), findsOneWidget);

      await tester.tap(find.text('Monthly'));
      await tester.pumpAndSettle();
      expect(find.text('Monthly Revenue Chart'), findsOneWidget);
      expect(find.byType(LineChart), findsOneWidget);
    },
  );

  testWidgets(
    'OffersScreen creates and toggles product-level discounts',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      final offerDoc = <String, dynamic>{
        'id': 'p1',
        'Title': 'A2 Cow Milk',
        'Price': 100,
        'SalePrice': 0,
        'Thumbnail': '',
        'discountConfig': null,
      };

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/offers' && options.method == 'GET') {
          return jsonResponseBody({
            'success': true,
            'data': [offerDoc],
          }, 200);
        }
        if (options.path == 'vendor/offers/p1' && options.method == 'PUT') {
          final body = Map<String, dynamic>.from(options.data as Map);
          offerDoc['discountConfig'] = body;
          offerDoc['SalePrice'] = 80;
          return jsonResponseBody({'success': true, 'data': offerDoc}, 200);
        }
        if (options.path == 'vendor/offers/p1/toggle' &&
            options.method == 'PATCH') {
          final body = Map<String, dynamic>.from(options.data as Map);
          offerDoc['discountConfig']['isActive'] = body['isActive'];
          offerDoc['SalePrice'] = body['isActive'] == true ? 80 : 0;
          return jsonResponseBody({'success': true, 'data': offerDoc}, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      Get.put(
        OfferRepository(
          api: OfferApiProvider(network: NetworkService(client: client)),
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const OffersScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('A2 Cow Milk'), findsOneWidget);
      expect(find.text('Create Discount'), findsOneWidget);

      await tester.tap(find.text('Create Discount'));
      await tester.pumpAndSettle();
      expect(find.byType(OfferFormSheet), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Discount Percentage (%)'),
        '20',
      );
      await tester.tap(find.text('Save Product Discount'));
      await tester.pumpAndSettle();

      expect(find.text('20% OFF'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);

      // Pause discount
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('Paused'), findsOneWidget);
    },
  );
}
