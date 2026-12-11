import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/data/models/offer_model.dart';
import 'package:vendor_cartify/features/offers/repositories/offer_repository.dart';
import 'package:vendor_cartify/features/products/controllers/product_controller.dart';

class OfferController extends GetxController {
  OfferController({
    required this._repository,
    this.autoLoad = true,
  });

  final OfferRepository _repository;
  final bool autoLoad;

  final RxList<ProductOfferModel> offers = <ProductOfferModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadOffers();
    }
  }

  Future<void> loadOffers() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      offers.assignAll(await _repository.fetchOffers());
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveOffer({
    required String productId,
    required String discountType,
    required double discountValue,
    DateTime? startDate,
    DateTime? endDate,
    required bool isActive,
  }) async {
    isSaving.value = true;
    try {
      final updated = await _repository.saveOffer(
        productId: productId,
        discountType: discountType,
        discountValue: discountValue,
        startDate: startDate,
        endDate: endDate,
        isActive: isActive,
      );
      _upsert(updated);
      _syncProducts();
      _showFeedback('Discount Saved', '${updated.title} discount updated.', false);
      return true;
    } catch (e) {
      _showFeedback('Save Failed', e.toString(), true);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> toggleOffer(ProductOfferModel offer, bool isActive) async {
    try {
      final updated = await _repository.toggleOffer(offer.productId, isActive);
      _upsert(updated);
      _syncProducts();
    } catch (e) {
      _showFeedback('Toggle Failed', e.toString(), true);
    }
  }

  void _upsert(ProductOfferModel updated) {
    final idx = offers.indexWhere((o) => o.productId == updated.productId);
    if (idx != -1) {
      offers[idx] = updated;
    } else {
      offers.insert(0, updated);
    }
  }

  void _syncProducts() {
    if (Get.isRegistered<ProductController>()) {
      Get.find<ProductController>().loadProducts(refresh: true);
    }
  }

  void _showFeedback(String title, String message, bool isError) {
    if (Get.testMode) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? AppColors.errorRed : AppColors.accentGreen,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
    );
  }
}
