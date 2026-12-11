import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/dashboard/screens/dashboard_screen.dart';
import 'package:vendor_cartify/features/earnings/screens/earnings_screen.dart';
import 'package:vendor_cartify/features/orders/screens/orders_screen.dart';
import 'package:vendor_cartify/features/products/controllers/product_controller.dart';
import 'package:vendor_cartify/features/products/repositories/product_repository.dart';
import 'package:vendor_cartify/features/products/screens/product_form_screen.dart';
import 'package:vendor_cartify/features/products/screens/products_screen.dart';
import 'package:vendor_cartify/features/profile/screens/profile_screen.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index >= 0 && index < 5 && index != _selectedIndex) {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      final vendor = authController.currentVendor.value;
      if (vendor == null) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      final pages = [
        DashboardScreen(
          vendor: vendor,
          onSelectTab: _selectTab,
          onAddProduct: () {
            if (!Get.isRegistered<ProductController>() &&
                Get.isRegistered<ProductRepository>()) {
              Get.put(
                ProductController(repository: Get.find<ProductRepository>()),
              );
            }
            _selectTab(1);
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const ProductFormScreen(),
              ),
            );
          },
          onManageInventory: () => Get.toNamed(Routes.inventory),
          onOpenAnalytics: () => Get.toNamed(Routes.analytics),
          onOpenOffers: () => Get.toNamed(Routes.offers),
          onOpenNotifications: () => Get.toNamed(Routes.notifications),
        ),
        const ProductsScreen(),
        const OrdersScreen(),
        const EarningsScreen(),
        ProfileScreen(
          vendor: vendor,
          isLoggingOut: authController.isSubmitting.value,
          onLogout: () => _confirmLogout(context, authController),
        ),
      ];

      return Scaffold(
        body: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Iconsax.home_2),
                selectedIcon: Icon(Iconsax.home_25),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.box),
                selectedIcon: Icon(Iconsax.box5),
                label: 'Products',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.receipt_item),
                selectedIcon: Icon(Iconsax.receipt_item5),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.wallet_3),
                selectedIcon: Icon(Iconsax.wallet_35),
                label: 'Earnings',
              ),
              NavigationDestination(
                icon: Icon(Iconsax.user),
                selectedIcon: Icon(Iconsax.user_tick),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    });
  }

  Future<void> _confirmLogout(
    BuildContext context,
    AuthController authController,
  ) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out of your vendor session?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await authController.logout();
    }
  }
}
