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
import 'package:vendor_cartify/features/inventory/controllers/inventory_controller.dart';
import 'package:vendor_cartify/features/inventory/repositories/inventory_repository.dart';

class StockHistoryScreen extends StatefulWidget {
  const StockHistoryScreen({
    super.key,
    this.productId,
    this.productTitle,
  });

  final String? productId;
  final String? productTitle;

  @override
  State<StockHistoryScreen> createState() => _StockHistoryScreenState();
}

class _StockHistoryScreenState extends State<StockHistoryScreen> {
  late final InventoryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<InventoryController>()
        ? Get.find<InventoryController>()
        : Get.put(
            InventoryController(
              repository: Get.find<InventoryRepository>(),
              autoLoad: false,
            ),
          );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadHistory(productId: widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.productTitle?.isNotEmpty == true
        ? '${widget.productTitle} History'
        : 'Stock Movement History';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Obx(() {
          if (_controller.isLoadingHistory.value &&
              _controller.history.isEmpty) {
            return ListView.separated(
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, _) => const ShimmerBox(
                width: double.infinity,
                height: 82,
                radius: 14,
              ),
            );
          }

          if (_controller.historyError.value != null &&
              _controller.history.isEmpty) {
            return ErrorStateWidget(
              title: 'History Unavailable',
              message: _controller.historyError.value!,
              onRetry: () => _controller.loadHistory(productId: widget.productId),
            );
          }

          if (_controller.history.isEmpty) {
            return const EmptyStateWidget(
              icon: Iconsax.clock,
              title: 'No Stock Movements Yet',
              message:
                  'Restocks, adjustments, and order deductions will be recorded here automatically.',
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () =>
                _controller.loadHistory(productId: widget.productId),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              itemCount: _controller.history.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final movement = _controller.history[index];
                final isPositive = movement.quantityChange >= 0;
                final deltaColor =
                    isPositive ? AppColors.accentGreen : AppColors.errorRed;
                final deltaText = isPositive
                    ? '+${movement.quantityChange}'
                    : '${movement.quantityChange}';

                return AppCard(
                  padding: const EdgeInsets.all(14),
                  radius: 14,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: deltaColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          deltaText,
                          style: AppTextStyles.title.copyWith(
                            color: deltaColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movement.productTitle.isNotEmpty
                                  ? movement.productTitle
                                  : movement.displayType,
                              style: AppTextStyles.subtitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${movement.displayType} • ${movement.previousStock} → ${movement.newStock}',
                              style: AppTextStyles.caption,
                            ),
                            if (movement.note.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                movement.note,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primaryText,
                                ),
                              ),
                            ],
                            if (movement.createdAt != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('dd MMM yyyy, hh:mm a')
                                    .format(movement.createdAt!.toLocal()),
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
