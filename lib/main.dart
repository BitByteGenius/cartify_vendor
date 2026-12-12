import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/app.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/network/network_service.dart';
import 'package:vendor_cartify/core/services/secure_storage_service.dart';
import 'package:vendor_cartify/data/providers/analytics_api_provider.dart';
import 'package:vendor_cartify/data/providers/auth_api_provider.dart';
import 'package:vendor_cartify/data/providers/category_api_provider.dart';
import 'package:vendor_cartify/data/providers/dashboard_api_provider.dart';
import 'package:vendor_cartify/data/providers/earnings_api_provider.dart';
import 'package:vendor_cartify/data/providers/inventory_api_provider.dart';
import 'package:vendor_cartify/data/providers/notification_api_provider.dart';
import 'package:vendor_cartify/data/providers/offer_api_provider.dart';
import 'package:vendor_cartify/data/providers/order_api_provider.dart';
import 'package:vendor_cartify/data/providers/product_api_provider.dart';
import 'package:vendor_cartify/data/providers/profile_api_provider.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';
import 'package:vendor_cartify/features/analytics/repositories/analytics_repository.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/categories/repositories/category_repository.dart';
import 'package:vendor_cartify/features/dashboard/repositories/dashboard_repository.dart';
import 'package:vendor_cartify/features/earnings/repositories/earnings_repository.dart';
import 'package:vendor_cartify/features/inventory/repositories/inventory_repository.dart';
import 'package:vendor_cartify/features/notifications/repositories/notification_repository.dart';
import 'package:vendor_cartify/features/offers/repositories/offer_repository.dart';
import 'package:vendor_cartify/features/orders/repositories/order_repository.dart';
import 'package:vendor_cartify/features/products/repositories/product_repository.dart';
import 'package:vendor_cartify/features/profile/repositories/profile_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final secureStorage = Get.put(SecureStorageService(), permanent: true);
  final savedBaseUrl = await secureStorage.getCustomBaseUrl();
  final dioClient = Get.put(
    DioClient(storage: secureStorage, initialBaseUrl: savedBaseUrl),
    permanent: true,
  );
  final networkService = Get.put(
    NetworkService(client: dioClient),
    permanent: true,
  );
  final authApiProvider = Get.put(
    AuthApiProvider(network: networkService),
    permanent: true,
  );
  final authRepository = Get.put(
    AuthRepository(api: authApiProvider, storage: secureStorage),
    permanent: true,
  );
  final dashboardApiProvider = Get.put(
    DashboardApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    DashboardRepository(api: dashboardApiProvider),
    permanent: true,
  );
  final productApiProvider = Get.put(
    ProductApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    ProductRepository(api: productApiProvider),
    permanent: true,
  );
  final categoryApiProvider = Get.put(
    CategoryApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    CategoryRepository(api: categoryApiProvider),
    permanent: true,
  );
  final inventoryApiProvider = Get.put(
    InventoryApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    InventoryRepository(api: inventoryApiProvider),
    permanent: true,
  );
  final orderApiProvider = Get.put(
    OrderApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    OrderRepository(api: orderApiProvider),
    permanent: true,
  );
  final earningsApiProvider = Get.put(
    EarningsApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    EarningsRepository(api: earningsApiProvider),
    permanent: true,
  );
  final analyticsApiProvider = Get.put(
    AnalyticsApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    AnalyticsRepository(api: analyticsApiProvider),
    permanent: true,
  );
  final offerApiProvider = Get.put(
    OfferApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    OfferRepository(api: offerApiProvider),
    permanent: true,
  );
  final notificationApiProvider = Get.put(
    NotificationApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    NotificationRepository(api: notificationApiProvider),
    permanent: true,
  );
  final profileApiProvider = Get.put(
    ProfileApiProvider(network: networkService),
    permanent: true,
  );
  Get.put(
    ProfileRepository(api: profileApiProvider, storage: secureStorage),
    permanent: true,
  );
  final authController = Get.put(
    AuthController(authRepository: authRepository),
    permanent: true,
  );

  dioClient.setOnUnauthorized(authController.handleSessionExpired);

  runApp(const VendorCartifyApp());
}
