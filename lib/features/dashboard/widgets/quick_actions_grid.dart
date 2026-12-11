import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';

class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({
    super.key,
    required this.onAddProduct,
    required this.onViewOrders,
    required this.onManageInventory,
    required this.onViewEarnings,
  });

  final VoidCallback onAddProduct;
  final VoidCallback onViewOrders;
  final VoidCallback onManageInventory;
  final VoidCallback onViewEarnings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions', style: AppTextStyles.title),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Iconsax.add_circle,
                label: 'Add Product',
                color: AppColors.primary,
                onTap: onAddProduct,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Iconsax.receipt_item,
                label: 'View Orders',
                color: AppColors.darkNavy,
                onTap: onViewOrders,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Iconsax.box_tick,
                label: 'Manage Inventory',
                color: AppColors.warningOrange,
                onTap: onManageInventory,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Iconsax.wallet_3,
                label: 'View Earnings',
                color: AppColors.accentGreen,
                onTap: onViewEarnings,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      radius: 14,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.subtitle.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
