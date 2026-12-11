import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';
import 'package:vendor_cartify/data/models/offer_model.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/offers/controllers/offer_controller.dart';
import 'package:vendor_cartify/features/offers/repositories/offer_repository.dart';
import 'package:vendor_cartify/features/offers/widgets/offer_form_sheet.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canManage = Get.isRegistered<AuthController>()
        ? (Get.find<AuthController>()
                .currentVendor
                .value
                ?.vendorProfile
                ?.canManageDiscounts ??
            true)
        : true;

    final controller = Get.isRegistered<OfferController>()
        ? Get.find<OfferController>()
        : Get.put(
            OfferController(repository: Get.find<OfferRepository>()),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Product Offers & Discounts')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.sm,
                AppSizes.screenPadding,
                AppSizes.sm,
              ),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Iconsax.discount_shape,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        canManage
                            ? 'Manage product-level discounts for your city. Marketplace banners and coupons are controlled by Super Admin.'
                            : 'Product discount management is currently disabled by Super Admin.',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.darkNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.offers.isEmpty) {
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, _) => const ShimmerBox(
                      width: double.infinity,
                      height: 100,
                      radius: 14,
                    ),
                  );
                }

                if (controller.errorMessage.value != null &&
                    controller.offers.isEmpty) {
                  return ErrorStateWidget(
                    title: 'Offers Unavailable',
                    message: controller.errorMessage.value!,
                    onRetry: controller.loadOffers,
                  );
                }

                if (controller.offers.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Iconsax.discount_shape,
                    title: 'No Products Available',
                    message:
                        'Add products in your catalogue to configure product-level discounts.',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: controller.loadOffers,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    itemCount: controller.offers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final offer = controller.offers[index];
                      return _OfferCard(
                        offer: offer,
                        canManage: canManage,
                        onEdit: () => _openOfferForm(context, offer),
                        onToggle: (val) => controller.toggleOffer(offer, val),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openOfferForm(
    BuildContext context,
    ProductOfferModel offer,
  ) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => OfferFormSheet(offer: offer),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.canManage,
    required this.onEdit,
    required this.onToggle,
  });

  final ProductOfferModel offer;
  final bool canManage;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final badgeText = offer.hasConfiguredDiscount
        ? (offer.discountType == 'fixed'
            ? '₹${offer.discountValue.toStringAsFixed(0)} OFF'
            : '${offer.discountValue.toStringAsFixed(0)}% OFF')
        : 'No Discount';

    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  offer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: offer.isActive
                      ? AppColors.accentGreenSoft
                      : AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: offer.isActive
                        ? AppColors.accentGreen
                        : AppColors.secondaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Selling: ${AppFormatters.currency(offer.effectivePrice)}',
                style: AppTextStyles.subtitle.copyWith(color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              if (offer.effectivePrice < offer.mrp)
                Text(
                  'MRP ${AppFormatters.currency(offer.mrp)}',
                  style: AppTextStyles.caption.copyWith(
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
          if (offer.startDate != null || offer.endDate != null) ...[
            const SizedBox(height: 4),
            Text(
              'Schedule: ${offer.startDate != null ? DateFormat('dd MMM').format(offer.startDate!) : 'Now'} → ${offer.endDate != null ? DateFormat('dd MMM').format(offer.endDate!) : 'No expiry'}',
              style: AppTextStyles.caption.copyWith(fontSize: 11),
            ),
          ],
          if (canManage) ...[
            const Divider(height: 18),
            Row(
              children: [
                if (offer.hasConfiguredDiscount) ...[
                  Transform.scale(
                    scale: 0.82,
                    child: Switch(
                      value: offer.isActive,
                      activeThumbColor: AppColors.accentGreen,
                      onChanged: onToggle,
                    ),
                  ),
                  Text(
                    offer.isActive ? 'Active' : 'Paused',
                    style: AppTextStyles.caption,
                  ),
                ],
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: onEdit,
                  icon: const Icon(Iconsax.edit_2, size: 16),
                  label: Text(
                    offer.hasConfiguredDiscount
                        ? 'Edit Discount'
                        : 'Create Discount',
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
