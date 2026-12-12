import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/data/models/category_model.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/features/dashboard/controllers/dashboard_controller.dart';
import 'package:vendor_cartify/features/products/repositories/product_repository.dart';

class ProductController extends GetxController {
  ProductController({
    required this._repository,
    this.autoLoad = true,
  });

  final ProductRepository _repository;
  final bool autoLoad;

  final RxList<VendorProductModel> products = <VendorProductModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isUploadingImages = false.obs;
  final RxnString errorMessage = RxnString();

  final RxString searchQuery = ''.obs;
  final RxString selectedCategoryId = ''.obs;
  final RxString statusFilter = 'all'.obs; // all, active, inactive
  final RxString stockFilter = 'all'.obs; // all, in_stock, low_stock, out_of_stock
  final RxString productTypeFilter = 'all'.obs; // all, single, variable
  final RxString sortBy = 'newest'.obs;
  final RxBool isGridView = false.obs;

  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxInt totalCount = 0.obs;

  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;

  bool get hasMore => currentPage.value < totalPages.value;

  List<CategoryModel> get topCategories =>
      categories.where((c) => c.isTopLevel).toList();

  List<CategoryModel> subcategoriesFor(String categoryId) =>
      categories.where((c) => c.parentId == categoryId).toList();

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadInitial();
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadInitial() async {
    await Future.wait([
      loadCategories(),
      loadProducts(refresh: true),
    ]);
  }

  Future<void> loadCategories() async {
    try {
      categories.value = await _repository.fetchCategories();
    } catch (_) {
      // Categories can reload when opening product form if transient error.
    }
  }

  Future<void> loadProducts({bool refresh = true}) async {
    if (refresh) {
      currentPage.value = 1;
      isLoading.value = true;
    } else {
      if (!hasMore || isLoadingMore.value) return;
      isLoadingMore.value = true;
    }
    errorMessage.value = null;

    try {
      final nextPage = refresh ? 1 : currentPage.value + 1;
      final result = await _repository.fetchProducts(
        page: nextPage,
        limit: 20,
        search: searchQuery.value,
        categoryId: selectedCategoryId.value,
        status: statusFilter.value,
        stock: stockFilter.value,
        productType: productTypeFilter.value,
        sort: sortBy.value,
      );

      if (refresh) {
        products.assignAll(result.items);
      } else {
        products.addAll(result.items);
      }
      currentPage.value = result.page;
      totalPages.value = result.totalPages;
      totalCount.value = result.total;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      loadProducts(refresh: true);
    });
  }

  void setCategoryFilter(String categoryId) {
    selectedCategoryId.value = categoryId;
    loadProducts(refresh: true);
  }

  void setStatusFilter(String status) {
    statusFilter.value = status;
    loadProducts(refresh: true);
  }

  void setStockFilter(String stock) {
    stockFilter.value = stock;
    loadProducts(refresh: true);
  }

  void setProductTypeFilter(String productType) {
    productTypeFilter.value = productType;
    loadProducts(refresh: true);
  }

  void toggleViewMode() {
    isGridView.value = !isGridView.value;
  }

  String categoryLabelFor(VendorProductModel product) {
    final catName = categories
        .where((c) => c.id == product.categoryId)
        .map((c) => c.name)
        .firstOrNull;
    final subName = product.subcategoryId.isNotEmpty
        ? categories
            .where((c) => c.id == product.subcategoryId)
            .map((c) => c.name)
            .firstOrNull
        : null;
    if (catName != null && subName != null) return '$catName › $subName';
    return catName ?? subName ?? '';
  }

  void setSort(String sort) {
    sortBy.value = sort;
    loadProducts(refresh: true);
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedCategoryId.value = '';
    statusFilter.value = 'all';
    stockFilter.value = 'all';
    productTypeFilter.value = 'all';
    sortBy.value = 'newest';
    loadProducts(refresh: true);
  }

  Future<bool> toggleProductStatus(VendorProductModel product) async {
    final index = products.indexWhere((p) => p.id == product.id);
    if (index == -1) return false;

    final nextActive = !product.isActive;
    products[index] = product.copyWith(isActive: nextActive);

    try {
      final updated =
          await _repository.toggleProductStatus(product.id, nextActive);
      products[index] = updated;
      _refreshDashboardIfRegistered();
      return true;
    } catch (e) {
      products[index] = product;
      _showError('Status Update Failed', e.toString());
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    isSaving.value = true;
    try {
      await _repository.deleteProduct(id);
      products.removeWhere((p) => p.id == id);
      if (totalCount.value > 0) {
        totalCount.value = totalCount.value - 1;
      }
      _refreshDashboardIfRegistered();
      _showSuccess('Product Deleted', 'Product removed from your city catalogue.');
      return true;
    } catch (e) {
      _showError('Delete Failed', e.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> saveProduct(VendorProductModel product) async {
    isSaving.value = true;
    try {
      final isEditing = product.id.isNotEmpty;
      final saved = isEditing
          ? await _repository.updateProduct(product)
          : await _repository.createProduct(product);

      if (isEditing) {
        final idx = products.indexWhere((p) => p.id == saved.id);
        if (idx != -1) {
          products[idx] = saved;
        }
      } else {
        products.insert(0, saved);
        totalCount.value = totalCount.value + 1;
      }
      _refreshDashboardIfRegistered();
      _showSuccess(
        isEditing ? 'Product Updated' : 'Product Added',
        '${saved.title} has been saved.',
      );
      return true;
    } catch (e) {
      _showError('Save Failed', e.toString());
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<List<String>> uploadImages(List<String> filePaths) async {
    isUploadingImages.value = true;
    try {
      return await _repository.uploadImages(filePaths);
    } catch (e) {
      _showError('Image Upload Failed', e.toString());
      return const [];
    } finally {
      isUploadingImages.value = false;
    }
  }

  void _refreshDashboardIfRegistered() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().loadDashboard(isRefresh: true);
    }
  }

  void _showSuccess(String title, String message) {
    if (Get.testMode) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.accentGreen,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  void _showError(String title, String message) {
    if (Get.testMode) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.errorRed,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
    );
  }
}
