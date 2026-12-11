import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';
import 'package:vendor_cartify/features/orders/controllers/order_controller.dart';
import 'package:vendor_cartify/features/orders/repositories/order_repository.dart';
import 'package:vendor_cartify/features/orders/screens/order_details_screen.dart';
import 'package:vendor_cartify/features/orders/widgets/order_list_card.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const List<MapEntry<String, String>> _statusFilters = [
    MapEntry('all', 'All'),
    MapEntry('new', 'New'),
    MapEntry('accepted', 'Accepted'),
    MapEntry('processing', 'Processing'),
    MapEntry('ready_for_dispatch', 'Ready'),
    MapEntry('out_for_delivery', 'Out for Delivery'),
    MapEntry('delivered', 'Delivered'),
    MapEntry('cancelled', 'Cancelled'),
    MapEntry('returned', 'Returned'),
  ];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      final controller = Get.find<OrderController>();
      if (controller.hasMore &&
          !controller.isLoadingMore.value &&
          !controller.isLoading.value) {
        controller.loadOrders(refresh: false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<OrderController>()
        ? Get.find<OrderController>()
        : Get.put(
            OrderController(repository: Get.find<OrderRepository>()),
          );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            AppSizes.md,
            AppSizes.screenPadding,
            AppSizes.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Orders', style: AppTextStyles.headline),
                  ),
                  Obx(
                    () => Text(
                      '${controller.totalOrders.value} total',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search by customer, item, or payment...',
                  prefixIcon: const Icon(
                    Iconsax.search_normal,
                    size: 18,
                    color: AppColors.secondaryText,
                  ),
                  suffixIcon: Obx(
                    () => controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              controller.searchController.clear();
                              controller.onSearchChanged('');
                            },
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Obx(() {
                final active = controller.activeStatus.value;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _statusFilters.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        _StatusChip(
                          label: _statusFilters[i].value,
                          selected: active == _statusFilters[i].key,
                          onTap: () =>
                              controller.setStatusFilter(_statusFilters[i].key),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.orders.isEmpty) {
              return ListView.separated(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                itemCount: 5,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, _) => const ShimmerBox(
                  width: double.infinity,
                  height: 126,
                  radius: 14,
                ),
              );
            }

            if (controller.errorMessage.value != null &&
                controller.orders.isEmpty) {
              return ErrorStateWidget(
                title: 'Orders Unavailable',
                message: controller.errorMessage.value!,
                onRetry: () => controller.loadOrders(refresh: true),
              );
            }

            if (controller.orders.isEmpty) {
              return const EmptyStateWidget(
                icon: Iconsax.receipt_item,
                title: 'No Orders Found',
                message:
                    'Orders placed by customers in your assigned city will appear here.',
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => controller.loadOrders(refresh: true),
              child: ListView.separated(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.screenPadding,
                  AppSizes.sm,
                  AppSizes.screenPadding,
                  AppSizes.lg,
                ),
                itemCount:
                    controller.orders.length + (controller.hasMore ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  if (index >= controller.orders.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final order = controller.orders[index];
                  return OrderListCard(
                    order: order,
                    onTap: () => _openDetails(context, order),
                    onQuickAccept: order.canAccept
                        ? () => controller.acceptOrder(order.id)
                        : null,
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _openDetails(
    BuildContext context,
    VendorOrderModel order,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailsScreen(initialOrder: order),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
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
