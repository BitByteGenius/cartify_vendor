import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/app.dart';
import 'package:vendor_cartify/core/network/api_exception.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_theme.dart';
import 'package:vendor_cartify/core/utils/validators.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/providers/auth_api_provider.dart';
import 'package:vendor_cartify/data/providers/dashboard_api_provider.dart';
import 'package:vendor_cartify/data/providers/earnings_api_provider.dart';
import 'package:vendor_cartify/data/providers/order_api_provider.dart';
import 'package:vendor_cartify/data/providers/product_api_provider.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/authentication/screens/login_screen.dart';
import 'package:vendor_cartify/features/dashboard/repositories/dashboard_repository.dart';
import 'package:vendor_cartify/features/dashboard/screens/home_shell_screen.dart';
import 'package:vendor_cartify/features/earnings/repositories/earnings_repository.dart';
import 'package:vendor_cartify/features/orders/repositories/order_repository.dart';
import 'package:vendor_cartify/features/products/repositories/product_repository.dart';

class InMemorySecureStore implements KeyValueSecureStore {
  final Map<String, String> _data = {};

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

typedef MockHandler = ResponseBody Function(RequestOptions options);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final MockHandler handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options);
  }
}

ResponseBody jsonResponseBody(Map<String, dynamic> payload, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(payload),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

final Map<String, dynamic> sampleVendorPayload = {
  'id': 'vendor-1',
  'firstName': 'Aarav',
  'lastName': 'Sharma',
  'username': 'vendor_mumbai',
  'email': 'vendor@cartify.com',
  'phoneNumber': '9876543210',
  'role': 'vendor',
  'isActive': true,
  'isEmailVerified': true,
  'assignedCity': {
    'id': 'city-1',
    'name': 'Mumbai',
    'state': 'Maharashtra',
    'country': 'India',
    'code': 'MUM',
    'isActive': true,
  },
  'vendorProfile': {
    'businessName': 'FarmToBucket Mumbai Hub',
    'businessAddress': 'Plot 14, APMC Market, Vashi',
    'businessLogo': '',
    'accountStatus': 'active',
    'commissionRate': 10,
  },
};

void main() {
  tearDown(Get.reset);

  test('AppTheme uses the configured business color palette', () {
    final theme = AppTheme.lightTheme;
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });

  test('AppValidators validate email, mobile number, and passwords', () {
    expect(AppValidators.validateEmailOrPhone(''), isNotNull);
    expect(AppValidators.validateEmailOrPhone('bad@email'), isNotNull);
    expect(AppValidators.validateEmailOrPhone('12345'), isNotNull);
    expect(AppValidators.validateEmailOrPhone('vendor@cartify.com'), isNull);
    expect(AppValidators.validateEmailOrPhone('9876543210'), isNull);
    expect(AppValidators.validatePassword('12345'), isNotNull);
    expect(AppValidators.validatePassword('Vendor@123'), isNull);
    expect(
      AppValidators.validateConfirmPassword('Mismatch', 'Vendor@123'),
      isNotNull,
    );
    expect(
      AppValidators.validateConfirmPassword('Vendor@123', 'Vendor@123'),
      isNull,
    );
  });

  test('VendorUserModel parses assignedCity and vendorProfile', () {
    final user = VendorUserModel.fromJson(sampleVendorPayload);
    expect(user.fullName, 'Aarav Sharma');
    expect(user.displayBusinessName, 'FarmToBucket Mumbai Hub');
    expect(user.assignedCity?.name, 'Mumbai');
    expect(user.assignedCity?.state, 'Maharashtra');
    expect(user.accountStatus, 'active');
  });

  group('AuthRepository & Session Flow', () {
    test('login stores JWT securely and rejects non-vendor role', () async {
      final store = InMemorySecureStore();
      final storage = SecureStorageService(store: store);
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));
      var returnCustomer = false;

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/auth/login') {
          final user = Map<String, dynamic>.from(sampleVendorPayload);
          if (returnCustomer) user['role'] = 'user';
          return jsonResponseBody({
            'success': true,
            'data': {'token': 'jwt-abc-123', 'user': user},
          }, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      final repo = AuthRepository(
        api: AuthApiProvider(network: NetworkService(client: client)),
        storage: storage,
      );

      final vendor = await repo.login(
        identifier: 'vendor@cartify.com',
        password: 'Password123',
      );
      expect(vendor.assignedCity?.name, 'Mumbai');
      expect(await storage.getToken(), 'jwt-abc-123');

      returnCustomer = true;
      await expectLater(
        () => repo.login(
          identifier: 'user@cartify.com',
          password: 'Password123',
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('restoreSession verifies token and clears storage on 401', () async {
      final store = InMemorySecureStore();
      final storage = SecureStorageService(store: store);
      await storage.saveToken('expired-jwt');

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));
      var expired = false;
      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/auth/me') {
          if (expired) {
            return jsonResponseBody({'success': false, 'message': 'Expired'}, 401);
          }
          expect(options.headers['Authorization'], 'Bearer expired-jwt');
          return jsonResponseBody({
            'success': true,
            'data': {'user': sampleVendorPayload},
          }, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      final repo = AuthRepository(
        api: AuthApiProvider(network: NetworkService(client: client)),
        storage: storage,
      );

      final restored = await repo.restoreSession();
      expect(restored?.email, 'vendor@cartify.com');

      expired = true;
      final afterExpiry = await repo.restoreSession();
      expect(afterExpiry, isNull);
      expect(await storage.getToken(), isNull);
    });
  });

  testWidgets(
    'LoginScreen signs in vendor, shows locked city on HomeShellScreen, and logs out',
    (WidgetTester tester) async {
      final store = InMemorySecureStore();
      final storage = SecureStorageService(store: store);
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/auth/login') {
          return jsonResponseBody({
            'success': true,
            'data': {'token': 'jwt-live', 'user': sampleVendorPayload},
          }, 200);
        }
        if (options.path == 'vendor/auth/logout') {
          return jsonResponseBody({'success': true}, 200);
        }
        if (options.path == 'vendor/dashboard') {
          return jsonResponseBody({
            'success': true,
            'data': {
              'city': sampleVendorPayload['assignedCity'],
              'stats': {
                'todayRevenue': 1200,
                'todayOrders': 3,
                'totalOrders': 14,
                'pendingOrders': 4,
                'completedOrders': 9,
                'totalProducts': 20,
                'lowStockProducts': 2,
                'outOfStockProducts': 0,
              },
              'salesOverview': {
                'daily': 1200,
                'weekly': 5400,
                'monthly': 18500,
                'yearly': 92000,
                'dailySeries': [
                  {'date': '2026-12-05', 'label': 'Sat', 'revenue': 400, 'orders': 1},
                  {'date': '2026-12-06', 'label': 'Sun', 'revenue': 650, 'orders': 2},
                  {'date': '2026-12-07', 'label': 'Mon', 'revenue': 700, 'orders': 2},
                  {'date': '2026-12-08', 'label': 'Tue', 'revenue': 900, 'orders': 3},
                  {'date': '2026-12-09', 'label': 'Wed', 'revenue': 800, 'orders': 2},
                  {'date': '2026-12-10', 'label': 'Thu', 'revenue': 750, 'orders': 2},
                  {'date': '2026-12-11', 'label': 'Fri', 'revenue': 1200, 'orders': 3},
                ],
              },
              'orderOverview': {
                'newOrders': 2,
                'accepted': 1,
                'processing': 1,
                'readyForDispatch': 0,
                'outForDelivery': 0,
                'delivered': 9,
                'cancelled': 1,
                'returned': 0,
              },
              'revenueAnalytics': {
                'commissionRate': 10,
                'totalRevenue': 92000,
                'commissionAmount': 9200,
                'netEarnings': 82800,
                'pendingPayments': 3200,
                'availableBalance': 14500,
              },
            },
          }, 200);
        }
        if (options.path == 'vendor/categories') {
          return jsonResponseBody({'success': true, 'data': []}, 200);
        }
        if (options.path == 'vendor/products') {
          return jsonResponseBody({
            'success': true,
            'data': [],
            'pagination': {'total': 0, 'page': 1, 'limit': 20, 'totalPages': 1},
          }, 200);
        }
        if (options.path == 'vendor/orders') {
          return jsonResponseBody({
            'success': true,
            'data': [],
            'pagination': {'total': 0, 'page': 1, 'limit': 20, 'totalPages': 1},
          }, 200);
        }
        if (options.path == 'vendor/earnings') {
          return jsonResponseBody({
            'success': true,
            'data': {
              'summary': {},
              'transactions': [],
              'settlements': [],
            },
          }, 200);
        }
        return jsonResponseBody({'success': false}, 404);
      });

      final client = DioClient(storage: storage, dio: dio);
      final network = NetworkService(client: client);
      final repo = AuthRepository(
        api: AuthApiProvider(network: network),
        storage: storage,
      );
      Get.put(
        DashboardRepository(
          api: DashboardApiProvider(network: network),
        ),
      );
      Get.put(
        ProductRepository(
          api: ProductApiProvider(network: network),
        ),
      );
      Get.put(
        OrderRepository(
          api: OrderApiProvider(network: network),
        ),
      );
      Get.put(
        EarningsRepository(
          api: EarningsApiProvider(network: network),
        ),
      );
      final authController = Get.put(
        AuthController(authRepository: repo, autoBootstrap: false),
      );
      client.setOnUnauthorized(authController.handleSessionExpired);

      await tester.pumpWidget(
        const VendorCartifyApp(initialRoute: Routes.login),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      // Submit empty form shows validation messages
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Email or mobile number is required'), findsOneWidget);

      // Enter valid credentials
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'vendor@cartify.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Vendor@123',
      );
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.byType(HomeShellScreen), findsOneWidget);
      expect(find.text('FarmToBucket Mumbai Hub'), findsOneWidget);
      expect(find.text('Mumbai'), findsOneWidget);

      // Navigate to Profile tab and sign out
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign Out'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(await storage.getToken(), isNull);
    },
  );

  testWidgets(
    'LoginScreen bypasses invalid login when allowDemoBypass is enabled and stays on HomeShellScreen',
    (WidgetTester tester) async {
      final store = InMemorySecureStore();
      final storage = SecureStorageService(store: store);
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api/'));

      dio.httpClientAdapter = FakeHttpClientAdapter((options) {
        if (options.path == 'vendor/auth/login') {
          return jsonResponseBody(
            {'success': false, 'message': 'Invalid credentials'},
            401,
          );
        }
        if (options.path == 'vendor/dashboard') {
          return jsonResponseBody(
            {'success': false, 'message': 'Unauthorized'},
            401,
          );
        }
        return jsonResponseBody({'success': false}, 401);
      });

      final client = DioClient(storage: storage, dio: dio);
      final network = NetworkService(client: client);
      final repo = AuthRepository(
        api: AuthApiProvider(network: network),
        storage: storage,
      );
      Get.put(
        DashboardRepository(
          api: DashboardApiProvider(network: network),
        ),
      );
      Get.put(
        ProductRepository(
          api: ProductApiProvider(network: network),
        ),
      );
      Get.put(
        OrderRepository(
          api: OrderApiProvider(network: network),
        ),
      );
      Get.put(
        EarningsRepository(
          api: EarningsApiProvider(network: network),
        ),
      );
      final authController = Get.put(
        AuthController(
          authRepository: repo,
          autoBootstrap: false,
          allowDemoBypass: true,
        ),
      );
      client.setOnUnauthorized(authController.handleSessionExpired);

      await tester.pumpWidget(
        const VendorCartifyApp(initialRoute: Routes.login),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), '91234');
      await tester.enterText(find.byType(TextFormField).at(1), 'abc');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.byType(HomeShellScreen), findsOneWidget);
      expect(authController.isBypassSession.value, isTrue);
      expect(authController.currentVendor.value?.phoneNumber, '91234');
    },
  );
}
