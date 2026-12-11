import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';
import 'package:vendor_cartify/features/dashboard/controllers/dashboard_controller.dart';
import 'package:vendor_cartify/features/inventory/controllers/inventory_controller.dart';
import 'package:vendor_cartify/features/orders/repositories/order_repository.dart';

class OrderController extends GetxController {
  OrderController({
    required this._repository,
    this.autoLoad = true,
  });

  final OrderRepository _repository;
  final bool autoLoad;

  final RxList<VendorOrderModel> orders = <VendorOrderModel>[].obs;
  final Rx<VendorOrderModel?> selectedOrder = Rx<VendorOrderModel?>(null);

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isLoadingInvoice = false.obs;
  final RxnString errorMessage = RxnString();

  final RxString activeStatus = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxInt totalOrders = 0.obs;

  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;

  bool get hasMore => currentPage.value < totalPages.value;

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadOrders(refresh: true);
    }
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadOrders({bool refresh = true}) async {
    if (refresh) {
      currentPage.value = 1;
      isLoading.value = true;
    } else {
      if (!hasMore || isLoadingMore.value) return;
      isLoadingMore.value = true;
    }
    errorMessage.value = null;

    try {
      final page = refresh ? 1 : currentPage.value + 1;
      final result = await _repository.fetchOrders(
        page: page,
        status: activeStatus.value,
        search: searchQuery.value,
      );

      if (refresh) {
        orders.assignAll(result.items);
      } else {
        orders.addAll(result.items);
      }
      currentPage.value = result.page;
      totalPages.value = result.totalPages;
      totalOrders.value = result.total;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void setStatusFilter(String status) {
    activeStatus.value = status;
    loadOrders(refresh: true);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      loadOrders(refresh: true);
    });
  }

  Future<void> refreshOrderDetails(String id) async {
    try {
      final fresh = await _repository.fetchOrderDetails(id);
      selectedOrder.value = fresh;
      _upsertOrderInList(fresh);
    } catch (_) {}
  }

  Future<bool> acceptOrder(String id) async {
    return _performOrderMutation(
      () => _repository.acceptOrder(id),
      successTitle: 'Order Accepted',
      successMessage: 'Order is now accepted and ready for preparation.',
    );
  }

  Future<bool> rejectOrder(String id, String reason) async {
    return _performOrderMutation(
      () => _repository.rejectOrder(id, reason),
      successTitle: 'Order Rejected',
      successMessage: 'Order was cancelled and product stock was restored.',
    );
  }

  Future<bool> updateOrderStatus(
    String id,
    String nextStatus, {
    String note = '',
  }) async {
    return _performOrderMutation(
      () => _repository.updateStatus(id, nextStatus, note: note),
      successTitle: 'Status Updated',
      successMessage: 'Order moved to ${orderStatusLabel(nextStatus)}.',
    );
  }

  Future<OrderInvoiceModel?> loadInvoice(String id) async {
    isLoadingInvoice.value = true;
    try {
      return await _repository.fetchInvoice(id);
    } catch (e) {
      _showError('Invoice Unavailable', e.toString());
      return null;
    } finally {
      isLoadingInvoice.value = false;
    }
  }

  Future<bool> _performOrderMutation(
    Future<VendorOrderModel> Function() action, {
    required String successTitle,
    required String successMessage,
  }) async {
    isUpdating.value = true;
    try {
      final updated = await action();
      selectedOrder.value = updated;
      _upsertOrderInList(updated);
      _syncDependentModules();

      if (!Get.testMode) {
        Get.snackbar(
          successTitle,
          successMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.accentGreen,
          colorText: AppColors.white,
          margin: const EdgeInsets.all(16),
        );
      }
      return true;
    } catch (e) {
      _showError('Action Failed', e.toString());
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  void _upsertOrderInList(VendorOrderModel updated) {
    final idx = orders.indexWhere((o) => o.id == updated.id);
    if (idx != -1) {
      orders[idx] = updated;
    }
  }

  void _syncDependentModules() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().loadDashboard(isRefresh: true);
    }
    if (Get.isRegistered<InventoryController>()) {
      Get.find<InventoryController>().loadInventory(refresh: true);
    }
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
