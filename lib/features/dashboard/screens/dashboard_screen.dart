import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/city_badge.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/data/models/dashboard_model.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/features/dashboard/controllers/dashboard_controller.dart';
import 'package:vendor_cartify/features/dashboard/repositories/dashboard_repository.dart';
import 'package:vendor_cartify/features/dashboard/widgets/dashboard_skeleton.dart';
import 'package:vendor_cartify/features/dashboard/widgets/order_overview_card.dart';
import 'package:vendor_cartify/features/dashboard/widgets/quick_actions_grid.dart';
import 'package:vendor_cartify/features/dashboard/widgets/revenue_analytics_card.dart';
import 'package:vendor_cartify/features/dashboard/widgets/sales_overview_card.dart';
import 'package:vendor_cartify/features/dashboard/widgets/stat_kpi_card.dart';
import 'package:vendor_cartify/features/notifications/controllers/notification_controller.dart';
import 'package:vendor_cartify/features/notifications/repositories/notification_repository.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.vendor,
    required this.onSelectTab,
    this.onAddProduct,
    this.onManageInventory,
    this.onOpenAnalytics,
    this.onOpenOffers,
    this.onOpenNotifications,
  });

  final VendorUserModel vendor;
  final ValueChanged<int> onSelectTab;
  final VoidCallback? onAddProduct;
  final VoidCallback? onManageInventory;
  final VoidCallback? onOpenAnalytics;
  final VoidCallback? onOpenOffers;
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<DashboardController>()
        ? Get.find<DashboardController>()
        : Get.put(
            DashboardController(
              repository: Get.find<DashboardRepository>(),
            ),
          );

    return Obx(() {
      if (controller.isLoading.value && controller.dashboard.value == null) {
        return const DashboardSkeleton();
      }

      if (controller.errorMessage.value != null &&
          controller.dashboard.value == null) {
        return ErrorStateWidget(
          title: 'Dashboard Unavailable',
          message: controller.errorMessage.value!,
          onRetry: controller.loadDashboard,
        );
      }

      final data = controller.dashboard.value;
      if (data == null) {
        return const DashboardSkeleton();
      }

      final city = data.city ?? vendor.assignedCity;

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => controller.loadDashboard(isRefresh: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          'Hello, ${vendor.fullName}',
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
                  if (onOpenNotifications != null) ...[
                    const SizedBox(width: 8),
                    _NotificationBellButton(onTap: onOpenNotifications!),
                  ],
                ],
              ),
              if (controller.errorMessage.value != null) ...[
                const SizedBox(height: AppSizes.sm),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.warningOrangeSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Iconsax.warning_2,
                        size: 16,
                        color: AppColors.warningOrange,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Refresh failed: ${controller.errorMessage.value}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.lg),
              _TopStatsSection(stats: data.stats),
              const SizedBox(height: AppSizes.lg),
              QuickActionsGrid(
                onAddProduct: onAddProduct ?? () => onSelectTab(1),
                onViewOrders: () => onSelectTab(2),
                onManageInventory: onManageInventory ?? () => onSelectTab(1),
                onViewEarnings: () => onSelectTab(3),
              ),
              if (onOpenAnalytics != null || onOpenOffers != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (onOpenAnalytics != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onOpenAnalytics,
                          icon: const Icon(Iconsax.chart_21, size: 17),
                          label: const Text('Analytics'),
                        ),
                      ),
                    if (onOpenAnalytics != null && onOpenOffers != null)
                      const SizedBox(width: 10),
                    if (onOpenOffers != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onOpenOffers,
                          icon: const Icon(Iconsax.discount_shape, size: 17),
                          label: const Text('Offers'),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSizes.lg),
              SalesOverviewCard(
                salesOverview: data.salesOverview,
                selectedPeriod: controller.selectedPeriod.value,
                onSelectPeriod: controller.selectPeriod,
              ),
              const SizedBox(height: AppSizes.md),
              OrderOverviewCard(
                orderOverview: data.orderOverview,
                onViewOrders: () => onSelectTab(2),
              ),
              const SizedBox(height: AppSizes.md),
              RevenueAnalyticsCard(
                analytics: data.revenueAnalytics,
                onViewEarnings: () => onSelectTab(3),
              ),
              const SizedBox(height: AppSizes.md),
            ],
          ),
        ),
      );
    });
  }
}

class _TopStatsSection extends StatelessWidget {
  const _TopStatsSection({required this.stats});

  final DashboardStatsModel stats;

  @override
  Widget build(BuildContext context) {
    final cards = [
      StatKpiCard(
        label: "Today's Revenue",
        value: AppFormatters.currency(stats.todayRevenue),
        icon: Iconsax.money_recive,
        accentColor: AppColors.primary,
      ),
      StatKpiCard(
        label: "Today's Orders",
        value: AppFormatters.integer(stats.todayOrders),
        icon: Iconsax.shopping_bag,
        accentColor: AppColors.darkNavy,
      ),
      StatKpiCard(
        label: 'Total Orders',
        value: AppFormatters.integer(stats.totalOrders),
        icon: Iconsax.receipt_2,
        accentColor: AppColors.primary,
      ),
      StatKpiCard(
        label: 'Pending Orders',
        value: AppFormatters.integer(stats.pendingOrders),
        icon: Iconsax.clock,
        accentColor: AppColors.warningOrange,
      ),
      StatKpiCard(
        label: 'Completed Orders',
        value: AppFormatters.integer(stats.completedOrders),
        icon: Iconsax.tick_circle,
        accentColor: AppColors.accentGreen,
      ),
      StatKpiCard(
        label: 'Total Products',
        value: AppFormatters.integer(stats.totalProducts),
        icon: Iconsax.box,
        accentColor: AppColors.darkNavy,
      ),
      StatKpiCard(
        label: 'Low Stock Products',
        value: AppFormatters.integer(stats.lowStockProducts),
        icon: Iconsax.warning_2,
        accentColor: stats.lowStockProducts > 0
            ? AppColors.errorRed
            : AppColors.accentGreen,
        badgeText: stats.lowStockProducts > 0 ? 'Alert' : 'Healthy',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 680 ? 4 : 2;
        final rows = <Widget>[];
        for (var i = 0; i < cards.length; i += columns) {
          final rowItems = cards.sublist(
            i,
            (i + columns) > cards.length ? cards.length : i + columns,
          );
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = 0; j < columns; j++) ...[
                  if (j > 0) const SizedBox(width: 10),
                  Expanded(
                    child: j < rowItems.length
                        ? rowItems[j]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          );
          if (i + columns < cards.length) {
            rows.add(const SizedBox(height: 10));
          }
        }
        return Column(children: rows);
      },
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    NotificationController? notificationController;
    if (Get.isRegistered<NotificationController>()) {
      notificationController = Get.find<NotificationController>();
    } else if (Get.isRegistered<NotificationRepository>()) {
      notificationController = Get.put(
        NotificationController(repository: Get.find<NotificationRepository>()),
      );
    }

    Widget buildBell(int unread) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Iconsax.notification,
                size: 20,
                color: AppColors.darkNavy,
              ),
              if (unread > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorRed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (notificationController == null) {
      return buildBell(0);
    }

    return Obx(() => buildBell(notificationController!.unreadCount.value));
  }
}
