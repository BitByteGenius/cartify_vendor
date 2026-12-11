import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/data/models/inventory_model.dart';
import 'package:vendor_cartify/data/providers/category_api_provider.dart';
import 'package:vendor_cartify/data/providers/inventory_api_provider.dart';
import 'package:vendor_cartify/features/categories/repositories/category_repository.dart';
import 'package:vendor_cartify/features/categories/screens/categories_screen.dart';
import 'package:vendor_cartify/features/inventory/repositories/inventory_repository.dart';
import 'package:vendor_cartify/features/inventory/screens/inventory_screen.dart';
import 'package:vendor_cartify/features/inventory/screens/stock_history_screen.dart';

import 'widget_test.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  test('StockMovementModel formats displayType and parses fields', () {
    final movement = StockMovementModel.fromJson({
      'id': 'm1',
      'productId': 'p1',
      'productTitle': 'A2 Milk',
      'type': 'restock',
      'quantityChange': 10,
      'previousStock': 8,
      'newStock': 18,
      'note': 'Morning batch',
      'createdAt': '2026-12-11T10:00:00.000Z',
    });

    expect(movement.displayType, 'Restock');
    expect(movement.quantityChange, 10);
    expect(movement.newStock, 18);
    expect(movement.createdAt, isNotNull);
  });

  testWidgets(
    'CategoriesScreen shows read-only Admin categories and subcategories',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/categories') {
          return jsonResponseBody({
            'success': true,
            'data': [
              {
                'id': 'c1',
                'name': 'Fruits & Veg',
                'parentId': null,
                'image': '',
                'isActive': true,
                'productCount': 12,
              },
              {
                'id': 'c2',
                'name': 'Organic Apples',
                'parentId': 'c1',
                'image': '',
                'isActive': true,
                'productCount': 4,
              },
              {
                'id': 'c3',
                'name': 'Dairy & Eggs',
                'parentId': null,
                'image': '',
                'isActive': true,
                'productCount': 7,
              },
            ],
          }, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      Get.put(
        CategoryRepository(
          api: CategoryApiProvider(network: NetworkService(client: client)),
        ),
      );

      String? pickedCategory;
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: CategoriesScreen(
            onCategorySelected: (id) => pickedCategory = id,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fruits & Veg'), findsOneWidget);
      expect(find.text('Organic Apples'), findsOneWidget);
      expect(find.text('12 products • 1 subcategories'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Dairy');
      await tester.pumpAndSettle();
      expect(find.text('Dairy & Eggs'), findsOneWidget);
      expect(find.text('Fruits & Veg'), findsNothing);

      await tester.tap(find.text('Dairy & Eggs'));
      await tester.pumpAndSettle();
      expect(pickedCategory, 'c3');
    },
  );

  testWidgets(
    'InventoryScreen adjusts stock with validation and displays stock history',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      var currentStock = 8;
      final movements = <Map<String, dynamic>>[];

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/inventory') {
          return jsonResponseBody({
            'success': true,
            'data': {
              'items': [
                {
                  'id': 'p1',
                  'SKU': 'GR-001',
                  'Title': 'Fresh Mangoes',
                  'Price': 400,
                  'SalePrice': 320,
                  'Stock': currentStock,
                  'Thumbnail': '',
                  'unit': 'kg',
                  'lowStockThreshold': 10,
                },
              ],
              'summary': {
                'totalProducts': 1,
                'inStockCount': 1,
                'lowStockCount': currentStock <= 10 ? 1 : 0,
                'outOfStockCount': 0,
              },
            },
            'pagination': {'total': 1, 'page': 1, 'limit': 20, 'totalPages': 1},
          }, 200);
        }

        if (options.path == 'vendor/inventory/p1/adjust' &&
            options.method == 'PATCH') {
          final body = Map<String, dynamic>.from(options.data as Map);
          final prev = currentStock;
          final delta = (body['delta'] as num).toInt();
          currentStock = prev + delta;
          final movement = {
            'id': 'm1',
            'productId': 'p1',
            'productTitle': 'Fresh Mangoes',
            'type': body['type'],
            'quantityChange': delta,
            'previousStock': prev,
            'newStock': currentStock,
            'note': body['note'] ?? '',
            'createdAt': '2026-12-11T12:00:00.000Z',
          };
          movements.insert(0, movement);
          return jsonResponseBody({
            'success': true,
            'data': {
              'product': {
                'id': 'p1',
                'Title': 'Fresh Mangoes',
                'Price': 400,
                'Stock': currentStock,
                'Thumbnail': '',
                'unit': 'kg',
                'lowStockThreshold': 10,
              },
              'movement': movement,
            },
          }, 200);
        }

        if (options.path == 'vendor/inventory/p1/history' ||
            options.path == 'vendor/inventory/history') {
          return jsonResponseBody({
            'success': true,
            'data': movements,
            'pagination': {
              'total': movements.length,
              'page': 1,
              'limit': 25,
              'totalPages': 1,
            },
          }, 200);
        }

        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      Get.put(
        InventoryRepository(
          api: InventoryApiProvider(network: NetworkService(client: client)),
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const InventoryScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fresh Mangoes'), findsOneWidget);
      expect(find.text('8 kg'), findsOneWidget);

      // Open Adjust bottom sheet
      await tester.tap(find.text('Adjust'));
      await tester.pumpAndSettle();

      // Try invalid negative adjustment exceeding current stock (8 + (-10) < 0)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity Change (e.g. 10 or -3)'),
        '-10',
      );
      await tester.tap(find.text('Save Stock Update'));
      await tester.pumpAndSettle();
      expect(find.text('Resulting stock cannot be below 0'), findsOneWidget);

      // Enter valid restock (+12 -> 20 kg)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Quantity Change (e.g. 10 or -3)'),
        '12',
      );
      await tester.tap(find.text('Save Stock Update'));
      await tester.pumpAndSettle();

      expect(find.text('20 kg'), findsOneWidget);

      // Open Stock History screen for Fresh Mangoes
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.byType(StockHistoryScreen), findsOneWidget);
      expect(find.text('+12'), findsOneWidget);
      expect(find.text('Restock • 8 → 20'), findsOneWidget);
    },
  );
}
