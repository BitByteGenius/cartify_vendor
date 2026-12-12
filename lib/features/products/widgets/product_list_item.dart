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
    this.onPreview,
    this.categoryLabel = '',
  });

  final VendorProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleStatus;
  final VoidCallback? onPreview;
  final String categoryLabel;

  @override
  Widget build(BuildContext context) {
    final totalStock = product.effectiveTotalStock;
    final stockColor = product.isOutOfStock
        ? AppColors.errorRed
        : product.isLowStock
            ? AppColors.warningOrange
            : AppColors.accentGreen;
    final stockLabel = product.isOutOfStock
        ? 'Out of Stock'
        : product.isLowStock
            ? 'Low ($totalStock ${product.unit})'
            : '$totalStock ${product.unit} in stock';

    return AppCard(
      padding: const EdgeInsets.all(12),
      radius: 14,
      onTap: onPreview,
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 82,
                  height: 82,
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
                    if (product.brand != null || categoryLabel.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (product.brand != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  product.brand!.name,
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 11,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  Iconsax.verify5,
                                  size: 13,
                                  color: AppColors.secondary,
                                ),
                              ],
                            ),
                          if (categoryLabel.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSubtle,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                categoryLabel,
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 10,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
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
                          product.priceRangeLabel,
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.primary,
                            fontSize: 15,
                          ),
                        ),
                        if (!product.isVariableProduct && product.hasDiscount)
                          Text(
                            AppFormatters.currency(product.mrp),
                            style: AppTextStyles.caption.copyWith(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        if (product.hasDiscount)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.discountBadgeBackground,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${product.discountPercentage}% OFF',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                color: AppColors.discountBadgeText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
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
                        if (product.isVariableProduct)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${product.productVariations.length} Variants',
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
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
              if (onPreview != null)
                IconButton(
                  tooltip: 'Customer Preview',
                  onPressed: onPreview,
                  icon: const Icon(
                    Iconsax.eye,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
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
