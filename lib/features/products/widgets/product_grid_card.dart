import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';

class ProductGridCard extends StatelessWidget {
  const ProductGridCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onPreview,
    this.categoryLabel = '',
  });

  final VendorProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPreview;
  final String categoryLabel;

  @override
  Widget build(BuildContext context) {
    final stockColor = product.isOutOfStock
        ? AppColors.errorRed
        : product.isLowStock
            ? AppColors.warningOrange
            : AppColors.accentGreen;
    final stockLabel = product.isOutOfStock
        ? 'Out'
        : '${product.effectiveTotalStock} ${product.unit}';

    return AppCard(
      padding: const EdgeInsets.all(8),
      radius: 14,
      onTap: onPreview,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 122,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                product.thumbnail.isNotEmpty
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
                        size: 30,
                      ),
                if (product.hasDiscount)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.discountBadgeBackground,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${product.discountPercentage}%',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          color: AppColors.discountBadgeText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: product.isActive
                          ? AppColors.accentGreenSoft
                          : AppColors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      product.isActive ? 'Live' : 'Off',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: product.isActive
                            ? AppColors.accentGreen
                            : AppColors.secondaryText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.subtitle.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 3),
          if (product.brand != null)
            Row(
              children: [
                Flexible(
                  child: Text(
                    product.brand!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(fontSize: 11),
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  Iconsax.verify5,
                  size: 12,
                  color: AppColors.secondary,
                ),
              ],
            )
          else if (categoryLabel.isNotEmpty)
            Text(
              categoryLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(fontSize: 11),
            ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Text(
                  product.priceRangeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.primary,
                    fontSize: 13,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: stockColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  stockLabel,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 10,
                    color: stockColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: onPreview,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Iconsax.eye, size: 16, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Iconsax.edit_2,
                    size: 16,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Iconsax.trash,
                    size: 16,
                    color: AppColors.errorRed,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
