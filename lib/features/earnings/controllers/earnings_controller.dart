import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/data/models/earnings_model.dart';
import 'package:vendor_cartify/features/earnings/repositories/earnings_repository.dart';

class EarningsController extends GetxController {
  EarningsController({
    required this._repository,
    this.autoLoad = true,
  });

  final EarningsRepository _repository;
  final bool autoLoad;

  final Rx<EarningsOverviewModel?> overview = Rx<EarningsOverviewModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isExporting = false.obs;
  final RxnString errorMessage = RxnString();

  final RxString selectedPeriod = 'all'.obs; // all, 7d, 30d, this_month
  final RxInt selectedHistoryTab = 0.obs; // 0 = transactions, 1 = settlements

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadEarnings();
    }
  }

  Future<void> loadEarnings({bool isRefresh = false}) async {
    if (!isRefresh || overview.value == null) {
      isLoading.value = true;
    }
    errorMessage.value = null;

    try {
      overview.value =
          await _repository.fetchEarnings(period: selectedPeriod.value);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void setPeriod(String period) {
    selectedPeriod.value = period;
    loadEarnings();
  }

  void setHistoryTab(int index) {
    selectedHistoryTab.value = index;
  }

  Future<EarningsReportModel?> exportReport() async {
    isExporting.value = true;
    try {
      return await _repository.fetchEarningsReport(period: selectedPeriod.value);
    } catch (e) {
      if (!Get.testMode) {
        Get.snackbar(
          'Export Failed',
          e.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.errorRed,
          colorText: AppColors.white,
          margin: const EdgeInsets.all(16),
        );
      }
      return null;
    } finally {
      isExporting.value = false;
    }
  }
}
