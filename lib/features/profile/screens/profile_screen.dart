import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/city_badge.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/features/profile/controllers/profile_controller.dart';
import 'package:vendor_cartify/features/profile/repositories/profile_repository.dart';
import 'package:vendor_cartify/features/profile/screens/change_password_screen.dart';
import 'package:vendor_cartify/features/profile/screens/edit_profile_screen.dart';
import 'package:vendor_cartify/features/profile/screens/notification_preferences_screen.dart';
import 'package:vendor_cartify/features/profile/screens/support_info_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.vendor,
    required this.isLoggingOut,
    required this.onLogout,
  });

  final VendorUserModel vendor;
  final bool isLoggingOut;
  final VoidCallback onLogout;

  ProfileController? _maybeController() {
    if (Get.isRegistered<ProfileController>()) {
      return Get.find<ProfileController>();
    }
    if (Get.isRegistered<ProfileRepository>()) {
      return Get.put(
        ProfileController(repository: Get.find<ProfileRepository>()),
      );
    }
    return null;
  }

  String _resolveLogoUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final origin = ApiConstants.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    if (trimmed.startsWith('/')) {
      return '$origin$trimmed';
    }
    return '$origin/$trimmed';
  }

  Future<void> _pickAndUploadLogo(ProfileController controller) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (picked == null) return;
    await controller.uploadBusinessLogo(picked.path);
  }

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = vendor.assignedCity;
    final profileController = _maybeController();
    final logoUrl = _resolveLogoUrl(vendor.vendorProfile?.businessLogo ?? '');
    final statusUpper = vendor.accountStatus.toUpperCase();
    final isActive = vendor.accountStatus.toLowerCase() == 'active';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Vendor Profile', style: AppTextStyles.headline),
              ),
              TextButton.icon(
                onPressed: () =>
                    _pushScreen(context, EditProfileScreen(vendor: vendor)),
                icon: const Icon(Iconsax.edit_2, size: 16),
                label: const Text('Edit'),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _BusinessLogoAvatar(
                      logoUrl: logoUrl,
                      businessName: vendor.displayBusinessName,
                      controller: profileController,
                      onTapUpload: profileController == null
                          ? null
                          : () => _pickAndUploadLogo(profileController),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vendor.displayBusinessName,
                            style: AppTextStyles.title,
                          ),
                          const SizedBox(height: 2),
                          Text(vendor.fullName, style: AppTextStyles.body),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.accentGreenSoft
                                  : AppColors.warningOrangeSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              statusUpper,
                              style: AppTextStyles.caption.copyWith(
                                color: isActive
                                    ? AppColors.accentGreen
                                    : AppColors.warningOrange,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (city != null)
                  CityBadge(cityName: city.name, stateName: city.state),
                const SizedBox(height: 6),
                const Text(
                  AppStrings.cityLockedTooltip,
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: AppSizes.md),
                const Divider(height: 1),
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
                  label: 'Commission Rate',
                  value:
                      '${vendor.vendorProfile?.commissionRate ?? 10}% (Admin-set)',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),
          const Text('Workspace & Alerts', style: AppTextStyles.subtitle),
          const SizedBox(height: AppSizes.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsTile(
                  icon: Iconsax.notification,
                  color: AppColors.primary,
                  title: 'Notifications Center',
                  subtitle: 'Orders, stock alerts & admin notices',
                  onTap: () => Get.toNamed<void>(Routes.notifications),
                ),
                const Divider(height: 1),
                _SettingsTile(
                  icon: Iconsax.chart_21,
                  color: AppColors.accentGreen,
                  title: 'Analytics & Reports',
                  subtitle: 'Revenue trends & best-selling products',
                  onTap: () => Get.toNamed<void>(Routes.analytics),
                ),
                const Divider(height: 1),
                _SettingsTile(
                  icon: Iconsax.discount_shape,
                  color: AppColors.warningOrange,
                  title: 'Offers & Discounts',
                  subtitle: 'Schedule product-level discounts',
                  onTap: () => Get.toNamed<void>(Routes.offers),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),
          const Text('Account & Settings', style: AppTextStyles.subtitle),
          const SizedBox(height: AppSizes.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SettingsTile(
                  icon: Iconsax.key,
                  color: AppColors.darkNavy,
                  title: 'Change Password',
                  subtitle: 'Update your login password',
                  onTap: () =>
                      _pushScreen(context, const ChangePasswordScreen()),
                ),
                const Divider(height: 1),
                _SettingsTile(
                  icon: Iconsax.setting_2,
                  color: AppColors.primary,
                  title: 'Notification Preferences',
                  subtitle: 'Choose which alerts you receive',
                  onTap: () => _pushScreen(
                    context,
                    NotificationPreferencesScreen(
                      initialPreferences:
                          vendor.vendorProfile?.notificationPreferences,
                    ),
                  ),
                ),
                const Divider(height: 1),
                _SettingsTile(
                  icon: Iconsax.shield_tick,
                  color: AppColors.secondaryText,
                  title: 'Privacy Policy',
                  onTap: () => _pushScreen(
                    context,
                    SupportInfoScreen.privacyPolicy(),
                  ),
                ),
                const Divider(height: 1),
                _SettingsTile(
                  icon: Iconsax.document_text,
                  color: AppColors.secondaryText,
                  title: 'Terms & Conditions',
                  onTap: () => _pushScreen(
                    context,
                    SupportInfoScreen.termsAndConditions(),
                  ),
                ),
                const Divider(height: 1),
                _SettingsTile(
                  icon: Iconsax.message_question,
                  color: AppColors.secondaryText,
                  title: 'Help & Support',
                  onTap: () => _pushScreen(
                    context,
                    SupportInfoScreen.helpAndSupport(),
                  ),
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
          const SizedBox(height: AppSizes.md),
        ],
      ),
    );
  }
}

class _BusinessLogoAvatar extends StatelessWidget {
  const _BusinessLogoAvatar({
    required this.logoUrl,
    required this.businessName,
    required this.controller,
    required this.onTapUpload,
  });

  final String logoUrl;
  final String businessName;
  final ProfileController? controller;
  final VoidCallback? onTapUpload;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: logoUrl,
              fit: BoxFit.cover,
              placeholder: (_, _) => const Center(
                child: Icon(Iconsax.shop, color: AppColors.primary, size: 28),
              ),
              errorWidget: (_, _, _) => const Center(
                child: Icon(Iconsax.shop, color: AppColors.primary, size: 28),
              ),
            )
          : Center(
              child: Text(
                businessName.isNotEmpty
                    ? businessName[0].toUpperCase()
                    : 'V',
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        if (onTapUpload != null)
          Positioned(
            right: -6,
            bottom: -6,
            child: InkWell(
              onTap: onTapUpload,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
                child: controller == null
                    ? const Icon(
                        Iconsax.camera,
                        size: 13,
                        color: AppColors.white,
                      )
                    : Obx(
                        () => Icon(
                          controller!.isUploadingLogo.value
                              ? Iconsax.refresh
                              : Iconsax.camera,
                          size: 13,
                          color: AppColors.white,
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(
        title,
        style: AppTextStyles.subtitle.copyWith(fontSize: 14),
      ),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.caption)
          : null,
      trailing: const Icon(
        Iconsax.arrow_right_3,
        size: 16,
        color: AppColors.secondaryText,
      ),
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
