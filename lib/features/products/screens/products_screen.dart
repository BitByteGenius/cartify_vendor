import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/features/products/controllers/product_controller.dart';
import 'package:vendor_cartify/features/products/repositories/product_repository.dart';
import 'package:vendor_cartify/features/products/screens/product_form_screen.dart';
import 'package:vendor_cartify/features/products/widgets/product_customer_preview_sheet.dart';
import 'package:vendor_cartify/features/products/widgets/product_grid_card.dart';
import 'package:vendor_cartify/features/products/widgets/product_list_item.dart';
import 'package:vendor_cartify/features/products/widgets/product_list_skeleton.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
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
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      Get.find<ProductController>().loadMoreIfNeeded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ProductController>()
        ? Get.find<ProductController>()
        : Get.put(
            ProductController(repository: Get.find<ProductRepository>()),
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
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Products', style: AppTextStyles.headline),
                        Obx(
                          () => Text(
                            '${controller.totalCount.value} items in city catalogue',
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Product Offers',
                    onPressed: () => Get.toNamed(Routes.offers),
                    icon: const Icon(Iconsax.discount_shape),
                  ),
                  IconButton(
                    tooltip: 'Categories',
                    onPressed: () => Get.toNamed(Routes.categories),
                    icon: const Icon(Iconsax.category),
                  ),
                  IconButton(
                    tooltip: 'Inventory',
                    onPressed: () => Get.toNamed(Routes.inventory),
                    icon: const Icon(Iconsax.box_tick),
                  ),
                  const SizedBox(width: 4),
                  FilledButton.icon(
                    onPressed: () => _openForm(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Iconsax.add, size: 18),
                    label: const Text('Add Product'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.searchController,
                      onChanged: controller.onSearchChanged,
                      decoration: InputDecoration(
                        hintText: 'Search products or SKU...',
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
                  ),
                  const SizedBox(width: 8),
                  Obx(
                    () => InkWell(
                      onTap: controller.toggleViewMode,
                      borderRadius: BorderRadius.circular(12),
                      child: Tooltip(
                        message: controller.isGridView.value
                            ? 'Switch to List View'
                            : 'Switch to Grid View',
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Icon(
                            controller.isGridView.value
                                ? Iconsax.row_vertical
                                : Iconsax.element_3,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(
                    () => PopupMenuButton<String>(
                      initialValue: controller.sortBy.value,
                      onSelected: controller.setSort,
                      tooltip: 'Sort products',
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Iconsax.sort,
                          size: 20,
                          color: AppColors.primaryText,
                        ),
                      ),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'newest', child: Text('Newest First')),
                        PopupMenuItem(value: 'name', child: Text('Name (A–Z)')),
                        PopupMenuItem(
                          value: 'price_asc',
                          child: Text('MRP: Low to High'),
                        ),
                        PopupMenuItem(
                          value: 'price_desc',
                          child: Text('MRP: High to Low'),
                        ),
                        PopupMenuItem(
                          value: 'stock_asc',
                          child: Text('Stock: Low to High'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Obx(() {
                final status = controller.statusFilter.value;
                final stock = controller.stockFilter.value;
                final productType = controller.productTypeFilter.value;
                final hasActiveFilter = status != 'all' ||
                    stock != 'all' ||
                    productType != 'all' ||
                    controller.selectedCategoryId.value.isNotEmpty;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipButton(
                        label: 'All',
                        selected: status == 'all' &&
                            stock == 'all' &&
                            productType == 'all',
                        onTap: controller.clearFilters,
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Active',
                        selected: status == 'active',
                        onTap: () => controller.setStatusFilter(
                          status == 'active' ? 'all' : 'active',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Disabled',
                        selected: status == 'inactive',
                        onTap: () => controller.setStatusFilter(
                          status == 'inactive' ? 'all' : 'inactive',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Low Stock',
                        selected: stock == 'low_stock',
                        onTap: () => controller.setStockFilter(
                          stock == 'low_stock' ? 'all' : 'low_stock',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Out of Stock',
                        selected: stock == 'out_of_stock',
                        onTap: () => controller.setStockFilter(
                          stock == 'out_of_stock' ? 'all' : 'out_of_stock',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Variable Packs',
                        selected: productType == 'variable',
                        onTap: () => controller.setProductTypeFilter(
                          productType == 'variable' ? 'all' : 'variable',
                        ),
                      ),
                      if (controller.topCategories.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        _CategoryFilterChip(controller: controller),
                      ],
                      if (hasActiveFilter) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: controller.clearFilters,
                          child: const Text('Reset'),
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
            if (controller.isLoading.value && controller.products.isEmpty) {
              return const ProductListSkeleton();
            }

            if (controller.errorMessage.value != null &&
                controller.products.isEmpty) {
              return ErrorStateWidget(
                title: 'Failed to Load Products',
                message: controller.errorMessage.value!,
                onRetry: () => controller.loadProducts(refresh: true),
              );
            }

            if (controller.products.isEmpty) {
              return EmptyStateWidget(
                icon: Iconsax.box,
                title: 'No Products Found',
                message:
                    'Add products to your city catalogue or adjust your search and filters.',
                actionLabel: 'Add Product',
                onAction: () => _openForm(context),
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => controller.loadProducts(refresh: true),
              child: controller.isGridView.value
                  ? GridView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.screenPadding,
                        AppSizes.sm,
                        AppSizes.screenPadding,
                        AppSizes.lg,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 256,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: controller.products.length,
                      itemBuilder: (_, index) {
                        final product = controller.products[index];
                        final catLabel = controller.categoryLabelFor(product);
                        return ProductGridCard(
                          product: product,
                          categoryLabel: catLabel,
                          onEdit: () => _openForm(context, product: product),
                          onDelete: () =>
                              _confirmDelete(context, controller, product),
                          onPreview: () => ProductCustomerPreviewSheet.show(
                            context,
                            product: product,
                            categoryLabel: catLabel,
                            onEdit: () => _openForm(context, product: product),
                          ),
                        );
                      },
                    )
                  : ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.screenPadding,
                        AppSizes.sm,
                        AppSizes.screenPadding,
                        AppSizes.lg,
                      ),
                      itemCount: controller.products.length +
                          (controller.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        if (index >= controller.products.length) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Center(
                              child: controller.isLoadingMore.value
                                  ? const CircularProgressIndicator()
                                  : OutlinedButton(
                                      onPressed: () => controller.loadProducts(
                                        refresh: false,
                                      ),
                                      child: const Text('Load More Products'),
                                    ),
                            ),
                          );
                        }

                        final product = controller.products[index];
                        final catLabel = controller.categoryLabelFor(product);
                        return ProductListItem(
                          product: product,
                          categoryLabel: catLabel,
                          onEdit: () => _openForm(context, product: product),
                          onDelete: () =>
                              _confirmDelete(context, controller, product),
                          onToggleStatus: (_) =>
                              controller.toggleProductStatus(product),
                          onPreview: () => ProductCustomerPreviewSheet.show(
                            context,
                            product: product,
                            categoryLabel: catLabel,
                            onEdit: () => _openForm(context, product: product),
                          ),
                        );
                      },
                    ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _openForm(
    BuildContext context, {
    VendorProductModel? product,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(existingProduct: product),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ProductController controller,
    VendorProductModel product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
          'Remove "${product.title}" from your city catalogue? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteProduct(product.id);
    }
  }
}

extension on ProductController {
  void loadMoreIfNeeded() {
    if (hasMore && !isLoadingMore.value && !isLoading.value) {
      loadProducts(refresh: false);
    }
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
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

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({required this.controller});

  final ProductController controller;

  @override
  Widget build(BuildContext context) {
    final selectedId = controller.selectedCategoryId.value;
    final selectedName = controller.topCategories
        .where((c) => c.id == selectedId)
        .map((c) => c.name)
        .firstOrNull;

    return PopupMenuButton<String>(
      initialValue: selectedId,
      onSelected: controller.setCategoryFilter,
      itemBuilder: (_) => [
        const PopupMenuItem(value: '', child: Text('All Categories')),
        ...controller.topCategories.map(
          (c) => PopupMenuItem(value: c.id, child: Text(c.name)),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selectedId.isNotEmpty
              ? AppColors.primary
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selectedId.isNotEmpty ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedName ?? 'Category',
              style: AppTextStyles.caption.copyWith(
                color: selectedId.isNotEmpty
                    ? AppColors.white
                    : AppColors.secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: selectedId.isNotEmpty
                  ? AppColors.white
                  : AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
