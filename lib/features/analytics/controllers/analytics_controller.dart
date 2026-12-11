import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/data/models/analytics_model.dart';
import 'package:vendor_cartify/features/analytics/repositories/analytics_repository.dart';

class AnalyticsController extends GetxController {
  AnalyticsController({
    required this._repository,
    this.autoLoad = true,
  });

  final AnalyticsRepository _repository;
  final bool autoLoad;

  final Rx<VendorAnalyticsModel?> analytics = Rx<VendorAnalyticsModel?>(null);
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  final RxString selectedPreset = '7d'.obs; // today, yesterday, 7d, 30d, this_month, custom
  final Rx<DateTimeRange?> customRange = Rx<DateTimeRange?>(null);
  final RxInt chartGranularity = 0.obs; // 0 = Daily, 1 = Weekly, 2 = Monthly

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadAnalytics();
    }
  }

  Future<void> loadAnalytics() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      analytics.value = await _repository.fetchAnalytics(
        preset: selectedPreset.value,
        from: customRange.value?.start,
        to: customRange.value?.end,
      );
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void setPreset(String preset) {
    selectedPreset.value = preset;
    if (preset != 'custom') {
      customRange.value = null;
    }
    loadAnalytics();
  }

  void setCustomRange(DateTimeRange range) {
    customRange.value = range;
    selectedPreset.value = 'custom';
    loadAnalytics();
  }

  void setChartGranularity(int index) {
    chartGranularity.value = index;
  }
}
