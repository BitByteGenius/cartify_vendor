import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';
import 'package:vendor_cartify/data/models/notification_model.dart';
import 'package:vendor_cartify/features/notifications/controllers/notification_controller.dart';
import 'package:vendor_cartify/features/notifications/repositories/notification_repository.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const List<({String value, String label})> _filters = [
    (value: 'all', label: 'All'),
    (value: 'orders', label: 'Orders'),
    (value: 'stock', label: 'Stock'),
    (value: 'payments', label: 'Payments'),
    (value: 'admin', label: 'Admin'),
  ];

  NotificationController _resolveController() {
    if (Get.isRegistered<NotificationController>()) {
      return Get.find<NotificationController>();
    }
    return Get.put(
      NotificationController(repository: Get.find<NotificationRepository>()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _resolveController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          Obx(() {
            if (controller.unreadCount.value == 0) {
              return const SizedBox.shrink();
            }
            return TextButton(
              onPressed: controller.markAllRead,
              child: const Text('Mark All Read'),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          _FilterStrip(controller: controller),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.notifications.isEmpty) {
                return const _NotificationsSkeleton();
              }

              if (controller.errorMessage.value != null &&
                  controller.notifications.isEmpty) {
                return ErrorStateWidget(
                  title: 'Unable to Load Notifications',
                  message: controller.errorMessage.value!,
                  onRetry: controller.loadNotifications,
                );
              }

              if (controller.notifications.isEmpty) {
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: controller.loadNotifications,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 80),
                      EmptyStateWidget(
                        icon: Iconsax.notification,
                        title: 'No Notifications',
                        message:
                            'You are all caught up. Updates on orders, stock alerts, settlements, and admin notices will appear here.',
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: controller.loadNotifications,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.screenPadding,
                    AppSizes.sm,
                    AppSizes.screenPadding,
                    AppSizes.lg,
                  ),
                  itemCount: controller.notifications.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSizes.sm),
                  itemBuilder: (context, index) {
                    final item = controller.notifications[index];
                    return _NotificationTile(
                      item: item,
                      onTap: () => controller.markRead(item),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _FilterStrip extends StatelessWidget {
  const _FilterStrip({required this.controller});

  final NotificationController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.screenPadding,
        vertical: AppSizes.sm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.cardBackground,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Obx(
        () => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: NotificationsScreen._filters.map((filter) {
              final selected = controller.activeFilter.value == filter.value;
              return Padding(
                padding: const EdgeInsets.only(right: AppSizes.sm),
                child: ChoiceChip(
                  label: Text(filter.label),
                  selected: selected,
                  onSelected: (_) => controller.setFilter(filter.value),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.onTap,
  });

  final VendorNotificationModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _styleForType(item.type);
    final isUnread = !item.isRead;
    final timestamp = item.createdAt != null
        ? DateFormat('dd MMM, hh:mm a').format(item.createdAt!.toLocal())
        : 'Just now';

    return AppCard(
      onTap: onTap,
      backgroundColor: isUnread
          ? AppColors.primaryLight.withValues(alpha: 0.28)
          : AppColors.cardBackground,
      borderColor: isUnread
          ? AppColors.primary.withValues(alpha: 0.35)
          : AppColors.border,
      padding: const EdgeInsets.all(AppSizes.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(style.icon, size: 20, color: style.color),
          ),
          const SizedBox(width: AppSizes.itemGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: AppTextStyles.subtitle.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isUnread) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primaryText.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: style.background,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        style.label,
                        style: AppTextStyles.caption.copyWith(
                          color: style.color,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(timestamp, style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ({IconData icon, Color color, Color background, String label}) _styleForType(
    String type,
  ) {
    switch (type) {
      case 'new_order':
        return (
          icon: Iconsax.shopping_bag,
          color: AppColors.primary,
          background: AppColors.primaryLight,
          label: 'New Order',
        );
      case 'order_cancelled':
        return (
          icon: Iconsax.close_circle,
          color: AppColors.errorRed,
          background: AppColors.errorRedSoft,
          label: 'Cancellation',
        );
      case 'low_stock':
        return (
          icon: Iconsax.warning_2,
          color: AppColors.warningOrange,
          background: AppColors.warningOrangeSoft,
          label: 'Low Stock',
        );
      case 'out_of_stock':
        return (
          icon: Iconsax.box_remove,
          color: AppColors.errorRed,
          background: AppColors.errorRedSoft,
          label: 'Out of Stock',
        );
      case 'payment_update':
        return (
          icon: Iconsax.card,
          color: AppColors.accentGreen,
          background: AppColors.accentGreenSoft,
          label: 'Payment',
        );
      case 'settlement_update':
        return (
          icon: Iconsax.wallet_check,
          color: AppColors.accentGreen,
          background: AppColors.accentGreenSoft,
          label: 'Settlement',
        );
      case 'admin_announcement':
      default:
        return (
          icon: Iconsax.notification_bing,
          color: AppColors.darkNavy,
          background: AppColors.surfaceSubtle,
          label: 'Admin Notice',
        );
    }
  }
}

class _NotificationsSkeleton extends StatelessWidget {
  const _NotificationsSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: AppSizes.sm),
      itemBuilder: (_, _) => const AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(width: 40, height: 40, radius: 12),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 160, height: 14, radius: 6),
                  SizedBox(height: 8),
                  ShimmerBox(width: double.infinity, height: 12, radius: 6),
                  SizedBox(height: 6),
                  ShimmerBox(width: 110, height: 10, radius: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
