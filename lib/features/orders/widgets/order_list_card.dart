import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';
import 'package:vendor_cartify/features/orders/widgets/order_status_badge.dart';

class OrderListCard extends StatelessWidget {
  const OrderListCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onQuickAccept,
  });

  final VendorOrderModel order;
  final VoidCallback onTap;
  final VoidCallback? onQuickAccept;

  @override
  Widget build(BuildContext context) {
    final dateText = order.orderDate != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(order.orderDate!.toLocal())
        : 'Date unavailable';

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.shortId,
                style: AppTextStyles.title.copyWith(fontSize: 15),
              ),
              const SizedBox(width: 8),
              OrderStatusBadge(status: order.status),
              const Spacer(),
              Text(
                AppFormatters.currency(order.totalAmount),
                style: AppTextStyles.title.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Iconsax.user,
                size: 15,
                color: AppColors.secondaryText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  order.customer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                ),
              ),
              Text(
                '${order.items.length} items',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Iconsax.calendar_1,
                size: 14,
                color: AppColors.secondaryText,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(dateText, style: AppTextStyles.caption),
              ),
              Text(
                order.paymentMethod,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              PaymentStatusBadge(paymentStatus: order.paymentStatus),
            ],
          ),
          if (order.canAccept && onQuickAccept != null) ...[
            const Divider(height: 18),
            Row(
              children: [
                const Text(
                  'Awaiting vendor confirmation',
                  style: AppTextStyles.caption,
                ),
                const Spacer(),
                FilledButton(
                  onPressed: onQuickAccept,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentGreen,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(0, 34),
                  ),
                  child: const Text('Accept Order'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
