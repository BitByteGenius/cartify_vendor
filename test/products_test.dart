import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/data/models/category_model.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/data/providers/product_api_provider.dart';
import 'package:vendor_cartify/features/products/repositories/product_repository.dart';
import 'package:vendor_cartify/features/products/screens/product_form_screen.dart';
import 'package:vendor_cartify/features/products/screens/products_screen.dart';

import 'widget_test.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  test('VendorProductModel calculates discount and stock flags accurately', () {
    final product = VendorProductModel.fromJson({
      'id': 'p1',
      'SKU': 'SKU-001',
      'Title': 'Organic Apples',
      'Price': 200,
      'SalePrice': 150,
      'Stock': 6,
      'Thumbnail': 'https://example.com/a.jpg',
      'unit': 'kg',
      'lowStockThreshold': 10,
      'isActive': true,
    });

    expect(product.effectiveSellingPrice, 150);
    expect(product.hasDiscount, isTrue);
    expect(product.discountPercentage, 25);
    expect(product.isLowStock, isTrue);
    expect(product.isOutOfStock, isFalse);

    final outOfStock = product.copyWith(stock: 0);
    expect(outOfStock.isOutOfStock, isTrue);
  });

  test('CategoryModel distinguishes top-level and subcategory items', () {
    final top = CategoryModel.fromJson({'id': 'c1', 'name': 'Fruits'});
    final sub = CategoryModel.fromJson({
      'id': 'c2',
      'name': 'Apples',
      'parentId': 'c1',
    });
    expect(top.isTopLevel, isTrue);
    expect(sub.isTopLevel, isFalse);
  });

  testWidgets(
    'ProductsScreen renders list, toggles status, adds product, and deletes product',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      final backendProducts = <Map<String, dynamic>>[
        {
          'id': 'p1',
          'SKU': 'GR-001',
          'Title': 'Fresh Mangoes',
          'Description': 'Alphonso mangoes',
          'Price': 400,
          'SalePrice': 320,
          'Stock': 8,
          'Thumbnail': 'https://example.com/mango.jpg',
          'Images': ['https://example.com/mango.jpg'],
          'CategoryId': 'cat-1',
          'unit': 'kg',
          'lowStockThreshold': 10,
          'isActive': true,
          'IsFeatured': false,
        },
      ];

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/categories') {
          return jsonResponseBody({
            'success': true,
            'data': [
              {'id': 'cat-1', 'name': 'Fruits & Veg', 'isActive': true},
            ],
          }, 200);
        }
        if (options.path == 'vendor/products' && options.method == 'GET') {
          return jsonResponseBody({
            'success': true,
            'data': backendProducts,
            'pagination': {
              'total': backendProducts.length,
              'page': 1,
              'limit': 20,
              'totalPages': 1,
            },
          }, 200);
        }
        if (options.path == 'vendor/products' && options.method == 'POST') {
          final body = Map<String, dynamic>.from(options.data as Map);
          final created = {
            ...body,
            'id': 'p2',
          };
          backendProducts.insert(0, created);
          return jsonResponseBody({'success': true, 'data': created}, 201);
        }
        if (options.path == 'vendor/products/p1/status' &&
            options.method == 'PATCH') {
          final body = Map<String, dynamic>.from(options.data as Map);
          backendProducts[0]['isActive'] = body['isActive'];
          return jsonResponseBody(
            {'success': true, 'data': backendProducts[0]},
            200,
          );
        }
        if (options.path == 'vendor/products/p1' &&
            options.method == 'DELETE') {
          backendProducts.removeWhere((p) => p['id'] == 'p1');
          return jsonResponseBody({'success': true}, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      Get.put(
        ProductRepository(
          api: ProductApiProvider(network: NetworkService(client: client)),
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: ProductsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fresh Mangoes'), findsOneWidget);
      expect(find.text('20% OFF'), findsOneWidget);
      expect(find.text('Low (8 kg)'), findsOneWidget);

      // Toggle product active switch
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(find.text('Disabled'), findsNWidgets(2)); // filter chip + status label

      // Open Add Product form & submit new product
      await tester.tap(find.text('Add Product'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductFormScreen), findsOneWidget);

      // Add image via URL dialog
      await tester.tap(find.text('Add URL'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'https://example.com/milk.jpg',
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Fill product form fields
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Product Name'),
        'A2 Cow Milk',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'MRP (₹)'),
        '100',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Selling Price (₹)'),
        '90',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Stock Quantity'),
        '40',
      );

      final createBtn = find.text('Create Product');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ProductsScreen), findsOneWidget);
      expect(find.text('A2 Cow Milk'), findsOneWidget);

      // Delete Fresh Mangoes
      final deleteButton = find.text('Delete').last;
      await tester.ensureVisible(deleteButton);
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Fresh Mangoes'), findsNothing);
    },
  );
}
