import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';
import 'package:vendor_cartify/features/categories/controllers/category_controller.dart';
import 'package:vendor_cartify/features/categories/repositories/category_repository.dart';
import 'package:vendor_cartify/features/products/controllers/product_controller.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, this.onCategorySelected});

  final ValueChanged<String>? onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CategoryController>()
        ? Get.find<CategoryController>()
        : Get.put(
            CategoryController(repository: Get.find<CategoryRepository>()),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Approved Categories')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.screenPadding,
                AppSizes.sm,
                AppSizes.screenPadding,
                AppSizes.sm,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Iconsax.lock_1,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Categories are approved by the Super Admin. Tap a category to filter your products.',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.darkNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.searchController,
                    onChanged: (v) => controller.searchQuery.value = v,
                    decoration: const InputDecoration(
                      hintText: 'Search categories or subcategories...',
                      prefixIcon: Icon(
                        Iconsax.search_normal,
                        size: 18,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.categories.isEmpty) {
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, _) => const ShimmerBox(
                      width: double.infinity,
                      height: 82,
                      radius: 14,
                    ),
                  );
                }

                if (controller.errorMessage.value != null &&
                    controller.categories.isEmpty) {
                  return ErrorStateWidget(
                    title: 'Categories Unavailable',
                    message: controller.errorMessage.value!,
                    onRetry: controller.loadCategories,
                  );
                }

                final tops = controller.filteredTopCategories;
                if (tops.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Iconsax.category,
                    title: 'No Categories Found',
                    message:
                        'No Admin-approved categories matched your search.',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: controller.loadCategories,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    itemCount: tops.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final cat = tops[index];
                      final subs = controller.subcategoriesFor(cat.id);
                      return AppCard(
                        onTap: () {
                          if (onCategorySelected != null) {
                            onCategorySelected!(cat.id);
                          } else if (Get.isRegistered<ProductController>()) {
                            Get.find<ProductController>()
                                .setCategoryFilter(cat.id);
                          }
                          Navigator.of(context).pop(cat.id);
                        },
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    color: AppColors.surfaceSubtle,
                                    child: cat.image.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: cat.image,
                                            fit: BoxFit.cover,
                                            placeholder: (_, _) => const Icon(
                                              Iconsax.category,
                                              color: AppColors.primary,
                                            ),
                                            errorWidget: (_, _, _) =>
                                                const Icon(
                                              Iconsax.category,
                                              color: AppColors.primary,
                                            ),
                                          )
                                        : const Icon(
                                            Iconsax.category,
                                            color: AppColors.primary,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(cat.name, style: AppTextStyles.title),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${cat.productCount} products • ${subs.length} subcategories',
                                        style: AppTextStyles.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Iconsax.arrow_right_3,
                                  size: 18,
                                  color: AppColors.secondaryText,
                                ),
                              ],
                            ),
                            if (subs.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: subs
                                    .map(
                                      (s) => Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceSubtle,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          s.name,
                                          style: AppTextStyles.caption.copyWith(
                                            fontSize: 11,
                                            color: AppColors.primaryText,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
