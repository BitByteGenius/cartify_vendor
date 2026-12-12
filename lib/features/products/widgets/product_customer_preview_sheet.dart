import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';

class ProductCustomerPreviewSheet extends StatefulWidget {
  const ProductCustomerPreviewSheet({
    super.key,
    required this.product,
    this.categoryLabel = '',
    this.onEdit,
  });

  final VendorProductModel product;
  final String categoryLabel;
  final VoidCallback? onEdit;

  static Future<void> show(
    BuildContext context, {
    required VendorProductModel product,
    String categoryLabel = '',
    VoidCallback? onEdit,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ProductCustomerPreviewSheet(
        product: product,
        categoryLabel: categoryLabel,
        onEdit: onEdit,
      ),
    );
  }

  @override
  State<ProductCustomerPreviewSheet> createState() =>
      _ProductCustomerPreviewSheetState();
}

class _ProductCustomerPreviewSheetState
    extends State<ProductCustomerPreviewSheet> {
  late String _selectedImage;
  final Map<String, String> _selectedAttributes = {};
  VendorProductVariationModel? _selectedVariation;

  List<String> get _allImages {
    final set = <String>{};
    if (widget.product.thumbnail.isNotEmpty) {
      set.add(widget.product.thumbnail);
    }
    set.addAll(widget.product.images.where((e) => e.isNotEmpty));
    for (final v in widget.product.productVariations) {
      if (v.image.isNotEmpty) set.add(v.image);
    }
    return set.toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedImage = widget.product.thumbnail.isNotEmpty
        ? widget.product.thumbnail
        : (_allImages.isNotEmpty ? _allImages.first : '');
    if (widget.product.productVariations.isNotEmpty) {
      _selectVariation(widget.product.productVariations.first);
    }
  }

  void _selectVariation(VendorProductVariationModel variation) {
    setState(() {
      _selectedVariation = variation;
      _selectedAttributes
        ..clear()
        ..addAll(variation.attributeValues);
      if (variation.image.isNotEmpty) {
        _selectedImage = variation.image;
      }
    });
  }

  void _onSelectAttribute(String attrName, String value) {
    setState(() {
      _selectedAttributes[attrName] = value;
      for (final v in widget.product.productVariations) {
        if (v.attributeValues.length == _selectedAttributes.length &&
            v.attributeValues.entries.every(
              (entry) => _selectedAttributes[entry.key] == entry.value,
            )) {
          _selectedVariation = v;
          if (v.image.isNotEmpty) {
            _selectedImage = v.image;
          }
          return;
        }
      }
      _selectedVariation = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final allImages = _allImages;
    final activeVar = _selectedVariation;
    final displayMrp = activeVar != null ? activeVar.price : product.mrp;
    final displayEffective =
        activeVar != null ? activeVar.effectivePrice : product.effectiveSellingPrice;
    final hasDiscount = activeVar != null
        ? activeVar.hasDiscount
        : product.hasDiscount;
    final discountPct = activeVar != null
        ? activeVar.discountPercentage
        : product.discountPercentage;
    final displayStock =
        activeVar != null ? activeVar.stock : product.effectiveTotalStock;

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                const Icon(Iconsax.eye, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Cartify Storefront Preview',
                    style: AppTextStyles.title,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(AppSizes.screenPadding),
              children: [
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: _selectedImage.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: CachedNetworkImage(
                                  imageUrl: _selectedImage,
                                  width: double.infinity,
                                  height: 220,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) => const Icon(
                                    Iconsax.image,
                                    size: 40,
                                    color: AppColors.secondaryText,
                                  ),
                                  errorWidget: (_, _, _) => const Icon(
                                    Iconsax.box,
                                    size: 40,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              )
                            : const Icon(
                                Iconsax.box,
                                size: 48,
                                color: AppColors.secondaryText,
                              ),
                      ),
                      if (discountPct > 0)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.discountBadgeBackground,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$discountPct% OFF',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.discountBadgeText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (allImages.length > 1) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 62,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: allImages.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final url = allImages[idx];
                        final selected = url == _selectedImage;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedImage = url),
                          child: Container(
                            width: 62,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CachedNetworkImage(
                              imageUrl: url,
                              fit: BoxFit.cover,
                              placeholder: (_, _) =>
                                  const Icon(Iconsax.image, size: 18),
                              errorWidget: (_, _, _) =>
                                  const Icon(Iconsax.box, size: 18),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (hasDiscount) ...[
                      Text(
                        AppFormatters.currency(displayMrp),
                        style: AppTextStyles.body.copyWith(
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      activeVar == null && product.isVariableProduct
                          ? product.priceRangeLabel
                          : AppFormatters.currency(displayEffective),
                      style: AppTextStyles.display.copyWith(
                        fontSize: 22,
                        color: AppColors.primary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: displayStock > 0
                            ? AppColors.accentGreenSoft
                            : AppColors.errorRedSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        displayStock > 0
                            ? 'In Stock ($displayStock ${product.unit})'
                            : 'Out of Stock',
                        style: AppTextStyles.caption.copyWith(
                          color: displayStock > 0
                              ? AppColors.accentGreen
                              : AppColors.errorRed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(product.title, style: AppTextStyles.headline),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (product.brand != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            product.brand!.name,
                            style: AppTextStyles.subtitle.copyWith(
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Iconsax.verify5,
                            size: 16,
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                    if (widget.categoryLabel.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.categoryLabel,
                          style: AppTextStyles.caption,
                        ),
                      ),
                  ],
                ),
                if (product.isVariableProduct &&
                    product.productAttributes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  ...product.productAttributes.map(
                    (attr) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(attr.name, style: AppTextStyles.subtitle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: attr.values.map((val) {
                            final isSelected =
                                _selectedAttributes[attr.name] == val;
                            return ChoiceChip(
                              label: Text(val),
                              selected: isSelected,
                              onSelected: (_) =>
                                  _onSelectAttribute(attr.name, val),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ],
                if (activeVar != null && activeVar.description.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      activeVar.description,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (product.description.isNotEmpty) ...[
                  const Text('Description', style: AppTextStyles.subtitle),
                  const SizedBox(height: 6),
                  Text(product.description, style: AppTextStyles.body),
                ],
              ],
            ),
          ),
          if (widget.onEdit != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: AppButton(
                  label: 'Edit Product',
                  icon: Iconsax.edit_2,
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onEdit!();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
