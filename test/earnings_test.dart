import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/data/models/earnings_model.dart';
import 'package:vendor_cartify/data/providers/earnings_api_provider.dart';
import 'package:vendor_cartify/features/earnings/repositories/earnings_repository.dart';
import 'package:vendor_cartify/features/earnings/screens/earnings_screen.dart';
import 'package:vendor_cartify/features/earnings/widgets/earnings_report_sheet.dart';

import 'widget_test.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  test('EarningsOverviewModel parses summary, transactions, and settlements', () {
    final model = EarningsOverviewModel.fromJson({
      'summary': {
        'totalSalesCount': 12,
        'totalSales': 9500,
        'grossRevenue': 9500,
        'commissionRate': 10,
        'marketplaceCommission': 950,
        'otherCharges': 0,
        'refunds': 200,
        'netEarnings': 8550,
        'pendingSettlement': 1200,
        'paidSettlement': 5000,
        'availableBalance': 2350,
      },
      'transactions': [
        {
          'id': 'tx1',
          'orderId': 'o1',
          'shortOrderId': '#000001',
          'type': 'order_credit',
          'amount': 1000,
          'commissionAmount': 100,
          'netAmount': 900,
          'status': 'completed',
          'paymentMethod': 'UPI',
          'transactionDate': '2026-12-11T10:00:00Z',
        },
      ],
      'settlements': [
        {
          'id': 's1',
          'settlementNumber': 'SET-2026-0001',
          'amount': 5000,
          'status': 'paid',
          'paymentMethod': 'NEFT',
          'settlementDate': '2026-12-08T10:00:00Z',
        },
      ],
    });

    expect(model.summary.netEarnings, 8550);
    expect(model.summary.availableBalance, 2350);
    expect(model.transactions.first.displayType, 'Order Earning');
    expect(model.settlements.first.settlementNumber, 'SET-2026-0001');
  });

  testWidgets(
    'EarningsScreen renders financial summary, switches to settlements, and exports report',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/earnings') {
          return jsonResponseBody({
            'success': true,
            'data': {
              'summary': {
                'totalSalesCount': 5,
                'totalSales': 4200,
                'grossRevenue': 4200,
                'commissionRate': 10,
                'marketplaceCommission': 420,
                'otherCharges': 0,
                'refunds': 150,
                'netEarnings': 3780,
                'pendingSettlement': 680,
                'paidSettlement': 2450,
                'availableBalance': 1450,
              },
              'transactions': [
                {
                  'id': 'tx1',
                  'orderId': 'o1',
                  'shortOrderId': '#99439011',
                  'type': 'order_credit',
                  'amount': 1450,
                  'commissionAmount': 145,
                  'netAmount': 1305,
                  'status': 'completed',
                  'paymentMethod': 'UPI',
                  'transactionDate': '2026-12-11T10:00:00Z',
                },
              ],
              'settlements': [
                {
                  'id': 's1',
                  'settlementNumber': 'SET-2026-0001',
                  'amount': 2450,
                  'status': 'paid',
                  'paymentMethod': 'NEFT Bank Transfer',
                  'referenceId': 'UTR9843120987',
                  'settlementDate': '2026-12-06T10:00:00Z',
                },
              ],
            },
          }, 200);
        }
        if (options.path == 'vendor/earnings/report') {
          return jsonResponseBody({
            'success': true,
            'data': {
              'filename': 'cartify-earnings-2026-12-11.csv',
              'generatedAt': '2026-12-11T12:00:00Z',
              'csv': 'Cartify Vendor Earnings Report\nGross Revenue,4200',
            },
          }, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      Get.put(
        EarningsRepository(
          api: EarningsApiProvider(network: NetworkService(client: client)),
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: EarningsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Available Balance'), findsOneWidget);
      expect(find.text('Financial Breakdown'), findsOneWidget);
      expect(find.text('Order Earning • #99439011'), findsOneWidget);

      // Switch to Settlements tab
      final settlementsSegment = find.text('Settlements (1)');
      await tester.ensureVisible(settlementsSegment);
      await tester.tap(settlementsSegment);
      await tester.pumpAndSettle();
      expect(find.text('SET-2026-0001'), findsOneWidget);

      // Export Report
      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();
      expect(find.byType(EarningsReportSheet), findsOneWidget);
      expect(find.text('cartify-earnings-2026-12-11.csv'), findsOneWidget);
    },
  );
}
