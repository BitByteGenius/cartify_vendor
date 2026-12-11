import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/features/inventory/controllers/inventory_controller.dart';
import 'package:vendor_cartify/features/inventory/repositories/inventory_repository.dart';
import 'package:vendor_cartify/features/inventory/screens/stock_history_screen.dart';
import 'package:vendor_cartify/features/inventory/widgets/stock_adjustment_sheet.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<InventoryController>()
        ? Get.find<InventoryController>()
        : Get.put(
            InventoryController(repository: Get.find<InventoryRepository>()),
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
        actions: [
          IconButton(
            tooltip: 'Stock Movement History',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const StockHistoryScreen(),
              ),
            ),
            icon: const Icon(Iconsax.clock),
          ),
        ],
      ),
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
              child: Column(
                children: [
                  Obx(() {
                    final sum = controller.summary.value;
                    return Row(
                      children: [
                        Expanded(
                          child: _SummaryPill(
                            label: 'Total',
                            value: '${sum.totalProducts}',
                            color: AppColors.darkNavy,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SummaryPill(
                            label: 'In Stock',
                            value: '${sum.inStockCount}',
                            color: AppColors.accentGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SummaryPill(
                            label: 'Low Stock',
                            value: '${sum.lowStockCount}',
                            color: AppColors.warningOrange,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SummaryPill(
                            label: 'Out',
                            value: '${sum.outOfStockCount}',
                            color: AppColors.errorRed,
                          ),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.searchController,
                    onChanged: controller.onSearchChanged,
                    decoration: const InputDecoration(
                      hintText: 'Search inventory by name or SKU...',
                      prefixIcon: Icon(
                        Iconsax.search_normal,
                        size: 18,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(() {
                    final active = controller.activeFilter.value;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _InvFilterChip(
                            label: 'All',
                            selected: active == 'all',
                            onTap: () => controller.setFilter('all'),
                          ),
                          const SizedBox(width: 8),
                          _InvFilterChip(
                            label: 'Low Stock Alerts',
                            selected: active == 'low_stock',
                            onTap: () => controller.setFilter('low_stock'),
                          ),
                          const SizedBox(width: 8),
                          _InvFilterChip(
                            label: 'Out of Stock',
                            selected: active == 'out_of_stock',
                            onTap: () => controller.setFilter('out_of_stock'),
                          ),
                          const SizedBox(width: 8),
                          _InvFilterChip(
                            label: 'Healthy',
                            selected: active == 'healthy',
                            onTap: () => controller.setFilter('healthy'),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.items.isEmpty) {
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, _) => const ShimmerBox(
                      width: double.infinity,
                      height: 108,
                      radius: 14,
                    ),
                  );
                }

                if (controller.errorMessage.value != null &&
                    controller.items.isEmpty) {
                  return ErrorStateWidget(
                    title: 'Inventory Unavailable',
                    message: controller.errorMessage.value!,
                    onRetry: () => controller.loadInventory(refresh: true),
                  );
                }

                if (controller.items.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Iconsax.box_tick,
                    title: 'No Matching Inventory',
                    message:
                        'No products matched your selected stock filter.',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => controller.loadInventory(refresh: true),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    itemCount: controller.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final item = controller.items[index];
                      return _InventoryItemCard(
                        product: item,
                        onAdjust: () => _openAdjustmentSheet(context, item),
                        onHistory: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StockHistoryScreen(
                              productId: item.id,
                              productTitle: item.title,
                            ),
                          ),
                        ),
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

  Future<void> _openAdjustmentSheet(
    BuildContext context,
    VendorProductModel product,
  ) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StockAdjustmentSheet(product: product),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.title.copyWith(color: color),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _InvFilterChip extends StatelessWidget {
  const _InvFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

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
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: selected ? AppColors.white : AppColors.secondaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _InventoryItemCard extends StatelessWidget {
  const _InventoryItemCard({
    required this.product,
    required this.onAdjust,
    required this.onHistory,
  });

  final VendorProductModel product;
  final VoidCallback onAdjust;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final badgeColor = product.isOutOfStock
        ? AppColors.errorRed
        : product.isLowStock
            ? AppColors.warningOrange
            : AppColors.accentGreen;
    final badgeText = product.isOutOfStock
        ? 'Out of Stock'
        : product.isLowStock
            ? 'Low Stock'
            : 'In Stock';

    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 14,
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
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.subtitle.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${product.sku.isNotEmpty ? 'SKU: ${product.sku} • ' : ''}Alert <= ${product.lowStockThreshold} ${product.unit}',
                      style: AppTextStyles.caption.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    color: badgeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Current Stock: ',
                style: AppTextStyles.caption,
              ),
              Text(
                '${product.stock} ${product.unit}',
                style: AppTextStyles.title.copyWith(
                  color: badgeColor,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onHistory,
                icon: const Icon(Iconsax.clock, size: 16),
                label: const Text('History'),
              ),
              const SizedBox(width: 4),
              FilledButton.tonal(
                onPressed: onAdjust,
                child: const Text('Adjust'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
