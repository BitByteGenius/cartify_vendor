import 'package:flutter/material.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/dashboard_model.dart';

class OrderOverviewCard extends StatelessWidget {
  const OrderOverviewCard({
    super.key,
    required this.orderOverview,
    this.onViewOrders,
  });

  final OrderOverviewModel orderOverview;
  final VoidCallback? onViewOrders;

  @override
  Widget build(BuildContext context) {
    final items = [
      _OrderStatusItem(
        label: 'New Orders',
        count: orderOverview.newOrders,
        color: AppColors.primary,
      ),
      _OrderStatusItem(
        label: 'Processing',
        count: orderOverview.processing + orderOverview.accepted,
        color: AppColors.warningOrange,
      ),
      _OrderStatusItem(
        label: 'Ready for Dispatch',
        count: orderOverview.readyForDispatch,
        color: AppColors.darkNavy,
      ),
      _OrderStatusItem(
        label: 'Out for Delivery',
        count: orderOverview.outForDelivery,
        color: const Color(0xFF0284C7),
      ),
      _OrderStatusItem(
        label: 'Delivered',
        count: orderOverview.delivered,
        color: AppColors.accentGreen,
      ),
      _OrderStatusItem(
        label: 'Cancelled',
        count: orderOverview.cancelled,
        color: AppColors.errorRed,
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Order Overview', style: AppTextStyles.title),
              ),
              if (onViewOrders != null)
                TextButton(
                  onPressed: onViewOrders,
                  child: const Text('View All'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < items.length; i++) ...[
            _OrderStatusRow(item: items[i]),
            if (i != items.length - 1) const Divider(height: 18),
          ],
        ],
      ),
    );
  }
}

class _OrderStatusItem {
  const _OrderStatusItem({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

class _OrderStatusRow extends StatelessWidget {
  const _OrderStatusRow({required this.item});

  final _OrderStatusItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: item.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            item.label,
            style: AppTextStyles.subtitle.copyWith(fontSize: 13),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: item.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            AppFormatters.integer(item.count),
            style: AppTextStyles.caption.copyWith(
              color: item.color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
