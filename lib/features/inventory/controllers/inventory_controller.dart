import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/data/models/inventory_model.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/features/dashboard/controllers/dashboard_controller.dart';
import 'package:vendor_cartify/features/inventory/repositories/inventory_repository.dart';
import 'package:vendor_cartify/features/products/controllers/product_controller.dart';

class InventoryController extends GetxController {
  InventoryController({
    required this._repository,
    this.autoLoad = true,
  });

  final InventoryRepository _repository;
  final bool autoLoad;

  final RxList<VendorProductModel> items = <VendorProductModel>[].obs;
  final Rx<InventorySummaryModel> summary =
      const InventorySummaryModel().obs;
  final RxList<StockMovementModel> history = <StockMovementModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isAdjusting = false.obs;
  final RxBool isLoadingHistory = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString historyError = RxnString();

  final RxString activeFilter = 'all'.obs; // all, low_stock, out_of_stock, healthy
  final RxString searchQuery = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;

  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;

  bool get hasMore => currentPage.value < totalPages.value;

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadInventory(refresh: true);
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadInventory({bool refresh = true}) async {
    if (refresh) {
      currentPage.value = 1;
      isLoading.value = true;
    } else if (!hasMore) {
      return;
    }
    errorMessage.value = null;

    try {
      final page = refresh ? 1 : currentPage.value + 1;
      final result = await _repository.fetchInventory(
        page: page,
        filter: activeFilter.value,
        search: searchQuery.value,
      );

      if (refresh) {
        items.assignAll(result.items);
      } else {
        items.addAll(result.items);
      }
      summary.value = result.summary;
      currentPage.value = result.page;
      totalPages.value = result.totalPages;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(String filter) {
    activeFilter.value = filter;
    loadInventory(refresh: true);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      loadInventory(refresh: true);
    });
  }

  Future<bool> adjustStock({
    required VendorProductModel product,
    required String mode,
    int? stock,
    int? delta,
    required String type,
    String reason = '',
    String note = '',
  }) async {
    isAdjusting.value = true;
    try {
      final updated = await _repository.adjustStock(
        productId: product.id,
        mode: mode,
        stock: stock,
        delta: delta,
        type: type,
        reason: reason,
        note: note,
      );

      await loadInventory(refresh: true);
      if (Get.isRegistered<ProductController>()) {
        Get.find<ProductController>().loadProducts(refresh: true);
      }
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().loadDashboard(isRefresh: true);
      }

      if (!Get.testMode) {
        Get.snackbar(
          'Stock Updated',
          '${updated.title} stock is now ${updated.stock} ${updated.unit}.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.accentGreen,
          colorText: AppColors.white,
          margin: const EdgeInsets.all(16),
        );
      }
      return true;
    } catch (e) {
      if (!Get.testMode) {
        Get.snackbar(
          'Update Failed',
          e.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.errorRed,
          colorText: AppColors.white,
          margin: const EdgeInsets.all(16),
        );
      }
      return false;
    } finally {
      isAdjusting.value = false;
    }
  }

  Future<void> loadHistory({String? productId}) async {
    isLoadingHistory.value = true;
    historyError.value = null;
    try {
      final result = await _repository.fetchStockHistory(productId: productId);
      history.assignAll(result.items);
    } catch (e) {
      historyError.value = e.toString();
    } finally {
      isLoadingHistory.value = false;
    }
  }
}
