import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/city_badge.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _selectedIndex = 0;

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
        _PhaseOneHomeOverview(vendor: vendor),
        const _ModulePlaceholder(
          icon: Iconsax.box,
          title: 'Product Catalogue',
          message:
              'Product management (add, edit, search, filters, and image uploads) will be implemented in Phase 3.',
        ),
        const _ModulePlaceholder(
          icon: Iconsax.receipt_item,
          title: 'Order Management',
          message:
              'City-isolated order processing and status workflows will be implemented in Phase 5.',
        ),
        const _ModulePlaceholder(
          icon: Iconsax.wallet_3,
          title: 'Earnings & Settlements',
          message:
              'Revenue, commission breakdowns, and settlement history will be implemented in Phase 6.',
        ),
        _VendorProfileTab(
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
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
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

class _PhaseOneHomeOverview extends StatelessWidget {
  const _PhaseOneHomeOverview({required this.vendor});

  final VendorUserModel vendor;

  @override
  Widget build(BuildContext context) {
    final city = vendor.assignedCity;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.displayBusinessName,
                      style: AppTextStyles.headline,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Welcome back, ${vendor.fullName}',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              if (city != null)
                CityBadge(
                  cityName: city.name,
                  stateName: city.state,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentGreenSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Iconsax.verify5,
                        color: AppColors.accentGreen,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Authenticated Vendor Session',
                            style: AppTextStyles.title,
                          ),
                          Text(
                            'JWT session verified with city isolation enabled',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                const Divider(),
                const SizedBox(height: AppSizes.md),
                _DetailRow(
                  label: 'Assigned City',
                  value: city != null
                      ? '${city.name}${city.state.isNotEmpty ? ', ${city.state}' : ''} (Locked)'
                      : 'Unassigned',
                ),
                const SizedBox(height: AppSizes.sm),
                _DetailRow(
                  label: 'Account Status',
                  value: vendor.accountStatus.toUpperCase(),
                ),
                const SizedBox(height: AppSizes.sm),
                _DetailRow(
                  label: 'Vendor Email',
                  value: vendor.email,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),
          AppCard(
            backgroundColor: AppColors.surfaceSubtle,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Iconsax.chart_21,
                  color: AppColors.primary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dashboard Analytics Next (Phase 2)',
                        style: AppTextStyles.subtitle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Real-time revenue, order counts, and inventory metrics from the backend will appear here once Phase 2 dashboard endpoints are wired.',
                        style: AppTextStyles.caption.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorProfileTab extends StatelessWidget {
  const _VendorProfileTab({
    required this.vendor,
    required this.isLoggingOut,
    required this.onLogout,
  });

  final VendorUserModel vendor;
  final bool isLoggingOut;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final city = vendor.assignedCity;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Vendor Profile', style: AppTextStyles.headline),
          const SizedBox(height: AppSizes.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vendor.displayBusinessName, style: AppTextStyles.title),
                const SizedBox(height: 4),
                Text(vendor.fullName, style: AppTextStyles.body),
                const SizedBox(height: 12),
                if (city != null)
                  CityBadge(cityName: city.name, stateName: city.state),
                const SizedBox(height: 8),
                const Text(
                  AppStrings.cityLockedTooltip,
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: AppSizes.md),
                const Divider(),
                const SizedBox(height: AppSizes.md),
                _DetailRow(label: 'Email', value: vendor.email),
                const SizedBox(height: AppSizes.sm),
                _DetailRow(
                  label: 'Mobile',
                  value: vendor.phoneNumber.isNotEmpty
                      ? vendor.phoneNumber
                      : 'Not set',
                ),
                const SizedBox(height: AppSizes.sm),
                _DetailRow(
                  label: 'Business Address',
                  value: (vendor.vendorProfile?.businessAddress ?? '').isNotEmpty
                      ? vendor.vendorProfile!.businessAddress
                      : 'Managed by Admin',
                ),
                const SizedBox(height: AppSizes.sm),
                _DetailRow(
                  label: 'Account Status',
                  value: vendor.accountStatus.toUpperCase(),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.lg),
          AppButton(
            label: 'Sign Out',
            icon: Iconsax.logout,
            isLoading: isLoggingOut,
            backgroundColor: AppColors.errorRed,
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}

class _ModulePlaceholder extends StatelessWidget {
  const _ModulePlaceholder({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: icon,
      title: title,
      message: message,
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 124,
          child: Text(label, style: AppTextStyles.caption),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.subtitle.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
