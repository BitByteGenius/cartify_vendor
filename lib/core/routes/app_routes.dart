import 'package:get/get.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/features/analytics/screens/analytics_screen.dart';
import 'package:vendor_cartify/features/authentication/screens/forgot_password_screen.dart';
import 'package:vendor_cartify/features/authentication/screens/login_screen.dart';
import 'package:vendor_cartify/features/authentication/screens/reset_password_screen.dart';
import 'package:vendor_cartify/features/authentication/screens/splash_screen.dart';
import 'package:vendor_cartify/features/categories/screens/categories_screen.dart';
import 'package:vendor_cartify/features/dashboard/screens/home_shell_screen.dart';
import 'package:vendor_cartify/features/inventory/screens/inventory_screen.dart';
import 'package:vendor_cartify/features/inventory/screens/stock_history_screen.dart';
import 'package:vendor_cartify/features/notifications/screens/notifications_screen.dart';
import 'package:vendor_cartify/features/offers/screens/offers_screen.dart';

class AppRoutes {
  AppRoutes._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(name: Routes.splash, page: () => const SplashScreen()),
    GetPage(name: Routes.login, page: () => const LoginScreen()),
    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
    ),
    GetPage(
      name: Routes.resetPassword,
      page: () => const ResetPasswordScreen(),
    ),
    GetPage(name: Routes.home, page: () => const HomeShellScreen()),
    GetPage(name: Routes.categories, page: () => const CategoriesScreen()),
    GetPage(name: Routes.inventory, page: () => const InventoryScreen()),
    GetPage(name: Routes.stockHistory, page: () => const StockHistoryScreen()),
    GetPage(name: Routes.analytics, page: () => const AnalyticsScreen()),
    GetPage(name: Routes.offers, page: () => const OffersScreen()),
    GetPage(name: Routes.notifications, page: () => const NotificationsScreen()),
  ];
}
