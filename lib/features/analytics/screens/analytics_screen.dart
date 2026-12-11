import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';
import 'package:vendor_cartify/features/analytics/controllers/analytics_controller.dart';
import 'package:vendor_cartify/features/analytics/repositories/analytics_repository.dart';
import 'package:vendor_cartify/features/analytics/widgets/category_sales_card.dart';
import 'package:vendor_cartify/features/analytics/widgets/revenue_chart_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  static const List<MapEntry<String, String>> _presets = [
    MapEntry('today', 'Today'),
    MapEntry('yesterday', 'Yesterday'),
    MapEntry('7d', 'Last 7 Days'),
    MapEntry('30d', 'Last 30 Days'),
    MapEntry('this_month', 'This Month'),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AnalyticsController>()
        ? Get.find<AnalyticsController>()
        : Get.put(
            AnalyticsController(repository: Get.find<AnalyticsRepository>()),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics & Reports')),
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
              child: Obx(() {
                final active = controller.selectedPreset.value;
                final custom = controller.customRange.value;
                final customLabel = custom != null
                    ? '${DateFormat('dd MMM').format(custom.start)} - ${DateFormat('dd MMM').format(custom.end)}'
                    : 'Custom Range';

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _presets.length; i++) ...[
                        _PresetChip(
                          label: _presets[i].value,
                          selected: active == _presets[i].key,
                          onTap: () => controller.setPreset(_presets[i].key),
                        ),
                        const SizedBox(width: 8),
                      ],
                      _PresetChip(
                        label: customLabel,
                        selected: active == 'custom',
                        icon: Iconsax.calendar_1,
                        onTap: () => _pickDateRange(context, controller),
                      ),
                    ],
                  ),
                );
              }),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.analytics.value == null) {
                  return ListView(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    children: const [
                      ShimmerBox(width: double.infinity, height: 90, radius: 14),
                      SizedBox(height: 12),
                      ShimmerBox(width: double.infinity, height: 240, radius: 16),
                      SizedBox(height: 12),
                      ShimmerBox(width: double.infinity, height: 180, radius: 16),
                    ],
                  );
                }

                if (controller.errorMessage.value != null &&
                    controller.analytics.value == null) {
                  return ErrorStateWidget(
                    title: 'Analytics Unavailable',
                    message: controller.errorMessage.value!,
                    onRetry: controller.loadAnalytics,
                  );
                }

                final data = controller.analytics.value;
                if (data == null) return const SizedBox.shrink();

                final perf = data.orderPerformance;

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: controller.loadAnalytics,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _MiniKpi(
                                label: 'Period Revenue',
                                value: AppFormatters.currency(data.totalRevenue),
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniKpi(
                                label: 'Fulfillment Rate',
                                value:
                                    '${perf.fulfillmentRate.toStringAsFixed(0)}%',
                                color: AppColors.accentGreen,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniKpi(
                                label: 'Avg Order',
                                value: AppFormatters.currency(
                                  perf.averageOrderValue,
                                ),
                                color: AppColors.darkNavy,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        RevenueChartCard(
                          granularity: controller.chartGranularity.value,
                          onGranularityChanged: controller.setChartGranularity,
                          daily: data.dailySalesChart,
                          weekly: data.weeklyRevenueChart,
                          monthly: data.monthlyRevenueChart,
                        ),
                        const SizedBox(height: AppSizes.md),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Order Performance',
                                style: AppTextStyles.title,
                              ),
                              const SizedBox(height: 12),
                              _PerfRow(
                                label: 'Total Orders',
                                value: '${perf.totalOrders}',
                                color: AppColors.darkNavy,
                              ),
                              const Divider(height: 16),
                              _PerfRow(
                                label: 'Delivered Orders',
                                value: '${perf.deliveredOrders}',
                                color: AppColors.accentGreen,
                              ),
                              const Divider(height: 16),
                              _PerfRow(
                                label: 'In-Progress Orders',
                                value: '${perf.pendingOrders}',
                                color: AppColors.warningOrange,
                              ),
                              const Divider(height: 16),
                              _PerfRow(
                                label: 'Cancelled / Returned',
                                value:
                                    '${perf.cancelledOrders + perf.returnedOrders} (${perf.cancellationRate.toStringAsFixed(0)}%)',
                                color: AppColors.errorRed,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),
                        CategorySalesCard(categories: data.categorySales),
                        const SizedBox(height: AppSizes.md),
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Best-Selling Products',
                                style: AppTextStyles.title,
                              ),
                              const SizedBox(height: 12),
                              if (data.bestSellingProducts.isEmpty)
                                const Text(
                                  'No product sales in the selected period.',
                                  style: AppTextStyles.caption,
                                )
                              else
                                for (var i = 0;
                                    i < data.bestSellingProducts.length;
                                    i++) ...[
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 14,
                                        backgroundColor: AppColors.primaryLight,
                                        child: Text(
                                          '${i + 1}',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              data.bestSellingProducts[i].title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextStyles.subtitle
                                                  .copyWith(fontSize: 13),
                                            ),
                                            Text(
                                              '${data.bestSellingProducts[i].unitsSold} units sold',
                                              style: AppTextStyles.caption,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        AppFormatters.currency(
                                          data.bestSellingProducts[i].revenue,
                                        ),
                                        style: AppTextStyles.subtitle
                                            .copyWith(color: AppColors.primary),
                                      ),
                                    ],
                                  ),
                                  if (i != data.bestSellingProducts.length - 1)
                                    const Divider(height: 16),
                                ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    AnalyticsController controller,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: controller.customRange.value ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 6)),
            end: now,
          ),
    );
    if (picked != null) {
      controller.setCustomRange(picked);
    }
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? AppColors.white : AppColors.secondaryText,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: selected ? AppColors.white : AppColors.secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniKpi extends StatelessWidget {
  const _MiniKpi({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title.copyWith(color: color, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _PerfRow extends StatelessWidget {
  const _PerfRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.subtitle.copyWith(fontSize: 13),
          ),
        ),
        Text(
          value,
          style: AppTextStyles.subtitle.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
