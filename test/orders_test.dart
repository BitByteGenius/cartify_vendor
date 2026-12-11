import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';
import 'package:vendor_cartify/data/providers/order_api_provider.dart';
import 'package:vendor_cartify/features/orders/repositories/order_repository.dart';
import 'package:vendor_cartify/features/orders/screens/order_details_screen.dart';
import 'package:vendor_cartify/features/orders/screens/orders_screen.dart';
import 'package:vendor_cartify/features/orders/widgets/order_invoice_sheet.dart';

import 'widget_test.dart';

void main() {
  setUp(() => Get.testMode = true);
  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  test('VendorOrderModel and OrderInvoiceModel compute totals and labels cleanly', () {
    final order = VendorOrderModel.fromJson({
      'id': '507f1f77bcf86cd799439011',
      'status': 'new',
      'totalAmount': 350,
      'discountAmount': 50,
      'deliveryCharge': 20,
      'paymentMethod': 'UPI',
      'paymentStatus': 'paid',
      'customer': {'id': 'u1', 'name': 'Priya Patel', 'phone': '9820012345'},
      'items': {
        'items': [
          {'productId': 'p1', 'title': 'Apples', 'price': 190, 'quantity': 2},
        ],
      },
      'allowedNextStatuses': ['accepted', 'processing', 'cancelled'],
    });

    expect(order.shortId, '#99439011');
    expect(order.displayStatus, 'New Order');
    expect(order.subtotal, 380);
    expect(order.canAccept, isTrue);
    expect(order.canReject, isTrue);

    final invoice = OrderInvoiceModel(
      invoiceNumber: 'INV-99439011',
      orderId: order.id,
      vendorBusinessName: 'Mumbai Hub',
      vendorCity: 'Mumbai',
      customerName: 'Priya Patel',
      items: order.items,
      subtotal: 380,
      discountAmount: 50,
      deliveryCharge: 20,
      totalAmount: 350,
      paymentMethod: 'UPI',
      paymentStatus: 'paid',
    );
    expect(invoice.toPlainText(), contains('INVOICE INV-99439011'));
    expect(invoice.toPlainText(), contains('Apples x2'));
  });

  testWidgets(
    'OrdersScreen lists orders, accepts order, progresses status, and views invoice',
    (WidgetTester tester) async {
      final storage = SecureStorageService(store: InMemorySecureStore());
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      final orderData = <String, dynamic>{
        'id': '507f1f77bcf86cd799439011',
        'status': 'new',
        'totalAmount': 520,
        'discountAmount': 30,
        'deliveryCharge': 20,
        'paymentMethod': 'Cash on Delivery',
        'paymentStatus': 'pending',
        'orderDate': '2026-12-11T09:30:00.000Z',
        'customer': {
          'id': 'u1',
          'name': 'Priya Patel',
          'email': 'priya@example.com',
          'phone': '9820012345',
        },
        'address': {
          'name': 'Priya Patel',
          'street': '12 Marine Drive',
          'city': 'Mumbai',
          'state': 'Maharashtra',
          'postalCode': '400001',
        },
        'items': {
          'items': [
            {
              'productId': 'p1',
              'title': 'Organic Basmati Rice',
              'price': 265,
              'quantity': 2,
            },
          ],
        },
        'timeline': [
          {
            'status': 'new',
            'note': 'Order placed',
            'timestamp': '2026-12-11T09:30:00.000Z',
            'actorRole': 'user',
          },
        ],
        'allowedNextStatuses': ['accepted', 'processing', 'cancelled'],
      };

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/orders' && options.method == 'GET') {
          return jsonResponseBody({
            'success': true,
            'data': [orderData],
            'pagination': {'total': 1, 'page': 1, 'limit': 20, 'totalPages': 1},
          }, 200);
        }
        if (options.path == 'vendor/orders/507f1f77bcf86cd799439011' &&
            options.method == 'GET') {
          return jsonResponseBody({'success': true, 'data': orderData}, 200);
        }
        if (options.path == 'vendor/orders/507f1f77bcf86cd799439011/accept' &&
            options.method == 'PATCH') {
          orderData['status'] = 'accepted';
          orderData['allowedNextStatuses'] = [
            'processing',
            'ready_for_dispatch',
            'cancelled',
          ];
          (orderData['timeline'] as List).add({
            'status': 'accepted',
            'note': 'Order accepted by vendor',
            'timestamp': '2026-12-11T09:35:00.000Z',
            'actorRole': 'vendor',
          });
          return jsonResponseBody({'success': true, 'data': orderData}, 200);
        }
        if (options.path == 'vendor/orders/507f1f77bcf86cd799439011/status' &&
            options.method == 'PATCH') {
          final body = Map<String, dynamic>.from(options.data as Map);
          orderData['status'] = body['status'];
          orderData['allowedNextStatuses'] = ['delivered', 'cancelled'];
          return jsonResponseBody({'success': true, 'data': orderData}, 200);
        }
        if (options.path == 'vendor/orders/507f1f77bcf86cd799439011/invoice') {
          return jsonResponseBody({
            'success': true,
            'data': {
              'invoiceNumber': 'INV-99439011',
              'orderId': '507f1f77bcf86cd799439011',
              'vendor': {
                'businessName': 'FarmToBucket Mumbai Hub',
                'city': 'Mumbai',
              },
              'customer': orderData['customer'],
              'deliveryAddress': orderData['address'],
              'items': [
                {
                  'productId': 'p1',
                  'title': 'Organic Basmati Rice',
                  'quantity': 2,
                  'unitPrice': 265,
                },
              ],
              'subtotal': 530,
              'discountAmount': 30,
              'deliveryCharge': 20,
              'totalAmount': 520,
              'paymentMethod': 'Cash on Delivery',
              'paymentStatus': 'pending',
            },
          }, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      Get.put(
        OrderRepository(
          api: OrderApiProvider(network: NetworkService(client: client)),
        ),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(body: OrdersScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('#99439011'), findsOneWidget);
      expect(find.text('Priya Patel'), findsOneWidget);
      expect(find.text('Accept Order'), findsOneWidget);

      // Tap order card to open OrderDetailsScreen
      await tester.tap(find.text('#99439011'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderDetailsScreen), findsOneWidget);
      expect(find.text('Organic Basmati Rice'), findsOneWidget);

      // Accept Order from details screen
      await tester.tap(find.text('Accept Order'));
      await tester.pumpAndSettle();
      expect(find.text('Mark Processing'), findsOneWidget);

      // Move order to Processing
      await tester.tap(find.text('Mark Processing'));
      await tester.pumpAndSettle();
      expect(find.text('Mark Delivered'), findsOneWidget);

      // View Invoice
      final invoiceBtn = find.text('View / Print Invoice');
      await tester.ensureVisible(invoiceBtn);
      await tester.tap(invoiceBtn);
      await tester.pumpAndSettle();
      expect(find.byType(OrderInvoiceSheet), findsOneWidget);
      expect(find.text('Invoice INV-99439011'), findsOneWidget);
    },
  );
}
