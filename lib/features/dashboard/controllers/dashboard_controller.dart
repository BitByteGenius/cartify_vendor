import 'package:get/get.dart';
import 'package:vendor_cartify/data/models/dashboard_model.dart';
import 'package:vendor_cartify/features/dashboard/repositories/dashboard_repository.dart';

enum SalesPeriod { daily, weekly, monthly, yearly }

class DashboardController extends GetxController {
  DashboardController({
    required this._repository,
    this.autoLoad = true,
  });

  final DashboardRepository _repository;
  final bool autoLoad;

  final Rx<DashboardSummaryModel?> dashboard = Rx<DashboardSummaryModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxnString errorMessage = RxnString();
  final Rx<SalesPeriod> selectedPeriod = SalesPeriod.weekly.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      loadDashboard();
    }
  }

  Future<void> loadDashboard({bool isRefresh = false}) async {
    if (isRefresh && dashboard.value != null) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;

    try {
      dashboard.value = await _repository.fetchDashboard();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  void selectPeriod(SalesPeriod period) {
    selectedPeriod.value = period;
  }

  double get activePeriodAmount {
    final sales = dashboard.value?.salesOverview;
    if (sales == null) return 0;
    switch (selectedPeriod.value) {
      case SalesPeriod.daily:
        return sales.daily;
      case SalesPeriod.weekly:
        return sales.weekly;
      case SalesPeriod.monthly:
        return sales.monthly;
      case SalesPeriod.yearly:
        return sales.yearly;
    }
  }
}
