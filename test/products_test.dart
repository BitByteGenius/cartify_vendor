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
import 'package:vendor_cartify/features/products/widgets/product_customer_preview_sheet.dart';
import 'package:vendor_cartify/features/products/widgets/product_grid_card.dart';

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

  test('VendorProductModel parses and serializes Cartify Brand, Attributes, and Variations', () {
    final variableProduct = VendorProductModel.fromJson({
      'id': 'p-var',
      'Title': 'Honeycrisp Apples',
      'Price': 220,
      'SalePrice': 179,
      'Stock': 10,
      'Thumbnail': 'https://example.com/apple.jpg',
      'ProductType': 'ProductType.variable',
      'Brand': {
        'Id': 'farmtobucket',
        'Name': 'FarmToBucket Fresh',
        'Images': 'https://example.com/brand.jpg',
        'IsFeatured': true,
      },
      'ProductAttributes': [
        {
          'Name': 'Pack Size',
          'Values': ['500g', '1kg'],
        },
      ],
      'ProductVariations': [
        {
          'Id': 'v1',
          'SKU': 'APP-500',
          'Price': 120,
          'SalePrice': 99,
          'Stock': 12,
          'AttributeValues': {'Pack Size': '500g'},
        },
        {
          'Id': 'v2',
          'SKU': 'APP-1K',
          'Price': 220,
          'SalePrice': 179,
          'Stock': 8,
          'AttributeValues': {'Pack Size': '1kg'},
        },
      ],
    });

    expect(variableProduct.isVariableProduct, isTrue);
    expect(variableProduct.effectiveTotalStock, 20);
    expect(variableProduct.brand?.name, 'FarmToBucket Fresh');
    expect(variableProduct.priceRangeLabel, '₹99 - ₹179');
    expect(variableProduct.discountPercentage, 19);

    final payload = variableProduct.toPayloadJson();
    expect(payload['ProductType'], 'ProductType.variable');
    expect((payload['Brand'] as Map)['Name'], 'FarmToBucket Fresh');
    expect((payload['ProductVariations'] as List).length, 2);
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

  testWidgets(
    'ProductsScreen supports Grid view, Customer Preview sheet, and creating Variable Pack products',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));
      Map<String, dynamic>? lastCreatedPayload;

      final backendProducts = <Map<String, dynamic>>[
        {
          'id': 'p-var-1',
          'SKU': 'APP-01',
          'Title': 'Honeycrisp Apples',
          'Description': 'Crisp orchard apples',
          'Price': 120,
          'SalePrice': 99,
          'Stock': 20,
          'Thumbnail': 'https://example.com/apple.jpg',
          'Images': ['https://example.com/apple.jpg'],
          'CategoryId': 'cat-1',
          'unit': 'kg',
          'ProductType': 'ProductType.variable',
          'Brand': {
            'Id': 'farmtobucket',
            'Name': 'FarmToBucket Fresh',
            'IsFeatured': true,
          },
          'ProductAttributes': [
            {
              'Name': 'Pack Size',
              'Values': ['500g', '1kg'],
            },
          ],
          'ProductVariations': [
            {
              'Id': 'v1',
              'SKU': 'APP-500',
              'Price': 120,
              'SalePrice': 99,
              'Stock': 12,
              'AttributeValues': {'Pack Size': '500g'},
            },
            {
              'Id': 'v2',
              'SKU': 'APP-1K',
              'Price': 220,
              'SalePrice': 179,
              'Stock': 8,
              'AttributeValues': {'Pack Size': '1kg'},
            },
          ],
          'isActive': true,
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
            'pagination': {'total': 1, 'page': 1, 'limit': 20, 'totalPages': 1},
          }, 200);
        }
        if (options.path == 'vendor/products' && options.method == 'POST') {
          lastCreatedPayload = Map<String, dynamic>.from(options.data as Map);
          return jsonResponseBody({
            'success': true,
            'data': {...lastCreatedPayload!, 'id': 'p-var-2'},
          }, 201);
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

      expect(find.text('FarmToBucket Fresh'), findsOneWidget);
      expect(find.text('2 Variants'), findsOneWidget);

      // Switch to Grid view
      await tester.tap(find.byTooltip('Switch to Grid View'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductGridCard), findsOneWidget);

      // Open Storefront Preview sheet from Grid card
      await tester.tap(find.text('Honeycrisp Apples'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCustomerPreviewSheet), findsOneWidget);
      expect(find.text('OjiKart Storefront Preview'), findsOneWidget);

      // Select 1kg variation chip inside preview
      await tester.drag(find.byType(ListView).last, const Offset(0, -450));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('1kg'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, '1kg'));
      await tester.pumpAndSettle();
      expect(find.text('In Stock (8 kg)'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Create new Variable product
      await tester.tap(find.text('Add Product'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add URL'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'https://example.com/rice.jpg',
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Product Name'),
        'Basmati Rice',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Brand Name (OjiKart Showcase)'),
        'Organic Harvest',
      );
      await tester.ensureVisible(find.text('Variable (Packs)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Variable (Packs)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Preset: Pack Size'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preset: Pack Size'));
      await tester.pumpAndSettle();

      final createBtn = find.text('Create Product');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      expect(lastCreatedPayload?['ProductType'], 'ProductType.variable');
      expect((lastCreatedPayload?['Brand'] as Map)['Name'], 'Organic Harvest');
      expect((lastCreatedPayload?['ProductVariations'] as List).length, 3);
    },
  );
}
