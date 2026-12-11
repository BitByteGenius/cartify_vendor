import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/profile/controllers/profile_controller.dart';
import 'package:vendor_cartify/features/profile/repositories/profile_repository.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key, this.initialPreferences});

  final NotificationPreferencesModel? initialPreferences;

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  late bool _orderAlerts;
  late bool _stockAlerts;
  late bool _paymentAlerts;
  late bool _adminAnnouncements;

  @override
  void initState() {
    super.initState();
    final currentPrefs = widget.initialPreferences ??
        (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>()
                .currentVendor
                .value
                ?.vendorProfile
                ?.notificationPreferences
            : null) ??
        const NotificationPreferencesModel();

    _orderAlerts = currentPrefs.orderAlerts;
    _stockAlerts = currentPrefs.stockAlerts;
    _paymentAlerts = currentPrefs.paymentAlerts;
    _adminAnnouncements = currentPrefs.adminAnnouncements;
  }

  ProfileController _resolveController() {
    if (Get.isRegistered<ProfileController>()) {
      return Get.find<ProfileController>();
    }
    return Get.put(
      ProfileController(repository: Get.find<ProfileRepository>()),
    );
  }

  Future<void> _save(ProfileController controller) async {
    final success = await controller.updateNotificationPreferences(
      NotificationPreferencesModel(
        orderAlerts: _orderAlerts,
        stockAlerts: _stockAlerts,
        paymentAlerts: _paymentAlerts,
        adminAnnouncements: _adminAnnouncements,
      ),
    );
    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _resolveController();

    return Scaffold(
      appBar: AppBar(title: const Text('Notification Preferences')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    value: _orderAlerts,
                    onChanged: (v) => setState(() => _orderAlerts = v),
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(
                      Iconsax.shopping_bag,
                      color: AppColors.primary,
                    ),
                    title: const Text(
                      'Order Alerts',
                      style: AppTextStyles.subtitle,
                    ),
                    subtitle: const Text(
                      'New orders, customer cancellations, and return updates.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile.adaptive(
                    value: _stockAlerts,
                    onChanged: (v) => setState(() => _stockAlerts = v),
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(
                      Iconsax.warning_2,
                      color: AppColors.warningOrange,
                    ),
                    title: const Text(
                      'Inventory & Stock Alerts',
                      style: AppTextStyles.subtitle,
                    ),
                    subtitle: const Text(
                      'Low stock threshold warnings and out-of-stock notices.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile.adaptive(
                    value: _paymentAlerts,
                    onChanged: (v) => setState(() => _paymentAlerts = v),
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(
                      Iconsax.wallet_check,
                      color: AppColors.accentGreen,
                    ),
                    title: const Text(
                      'Payments & Settlements',
                      style: AppTextStyles.subtitle,
                    ),
                    subtitle: const Text(
                      'Payout confirmations, commission deductions, and settlements.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile.adaptive(
                    value: _adminAnnouncements,
                    onChanged: (v) => setState(() => _adminAnnouncements = v),
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(
                      Iconsax.notification_bing,
                      color: AppColors.darkNavy,
                    ),
                    title: const Text(
                      'Admin Announcements',
                      style: AppTextStyles.subtitle,
                    ),
                    subtitle: const Text(
                      'Marketplace updates and city policy announcements.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Obx(
              () => AppButton(
                label: 'Save Preferences',
                icon: Iconsax.tick_circle,
                isLoading: controller.isSaving.value,
                onPressed: () => _save(controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
