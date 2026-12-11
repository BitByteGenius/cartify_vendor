import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';

class ProductListItem extends StatelessWidget {
  const ProductListItem({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  final VendorProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final stockColor = product.isOutOfStock
        ? AppColors.errorRed
        : product.isLowStock
            ? AppColors.warningOrange
            : AppColors.accentGreen;
    final stockLabel = product.isOutOfStock
        ? 'Out of Stock'
        : product.isLowStock
            ? 'Low (${product.stock} ${product.unit})'
            : '${product.stock} ${product.unit} in stock';

    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: 14,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 78,
                  height: 78,
                  color: AppColors.surfaceSubtle,
                  child: product.thumbnail.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.thumbnail,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => const Icon(
                            Iconsax.image,
                            color: AppColors.secondaryText,
                          ),
                          errorWidget: (_, _, _) => const Icon(
                            Iconsax.box,
                            color: AppColors.secondaryText,
                          ),
                        )
                      : const Icon(
                          Iconsax.box,
                          color: AppColors.secondaryText,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            product.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.subtitle.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (product.isFeatured)
                          Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Featured',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (product.sku.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'SKU: ${product.sku}',
                        style: AppTextStyles.caption.copyWith(fontSize: 11),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          AppFormatters.currency(product.effectiveSellingPrice),
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.primary,
                            fontSize: 15,
                          ),
                        ),
                        if (product.hasDiscount) ...[
                          Text(
                            AppFormatters.currency(product.mrp),
                            style: AppTextStyles.caption.copyWith(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentGreenSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${product.discountPercentage}% OFF',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                color: AppColors.accentGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: stockColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        stockLabel,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          color: stockColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Transform.scale(
                scale: 0.82,
                child: Switch(
                  value: product.isActive,
                  activeThumbColor: AppColors.accentGreen,
                  onChanged: onToggleStatus,
                ),
              ),
              Text(
                product.isActive ? 'Active' : 'Disabled',
                style: AppTextStyles.caption.copyWith(
                  color: product.isActive
                      ? AppColors.accentGreen
                      : AppColors.secondaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Iconsax.edit_2, size: 16),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.errorRed,
                ),
                icon: const Icon(Iconsax.trash, size: 16),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
