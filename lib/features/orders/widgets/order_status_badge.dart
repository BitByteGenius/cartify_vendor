import 'package:flutter/material.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';

Color orderStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'new':
    case 'pending':
      return AppColors.primary;
    case 'accepted':
      return const Color(0xFF4F46E5);
    case 'processing':
      return AppColors.warningOrange;
    case 'ready_for_dispatch':
      return AppColors.darkNavy;
    case 'out_for_delivery':
    case 'shipped':
      return const Color(0xFF0284C7);
    case 'delivered':
      return AppColors.accentGreen;
    case 'cancelled':
    case 'returned':
      return AppColors.errorRed;
    default:
      return AppColors.secondaryText;
  }
}

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        orderStatusLabel(status),
        style: AppTextStyles.caption.copyWith(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({super.key, required this.paymentStatus});

  final String paymentStatus;

  @override
  Widget build(BuildContext context) {
    final s = paymentStatus.toLowerCase();
    final color = s == 'paid'
        ? AppColors.accentGreen
        : s == 'failed'
            ? AppColors.errorRed
            : s == 'refunded'
                ? AppColors.secondaryText
                : AppColors.warningOrange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        paymentStatus.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
