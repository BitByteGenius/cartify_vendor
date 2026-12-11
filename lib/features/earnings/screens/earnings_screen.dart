import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/core/widgets/shimmer_box.dart';
import 'package:vendor_cartify/features/earnings/controllers/earnings_controller.dart';
import 'package:vendor_cartify/features/earnings/repositories/earnings_repository.dart';
import 'package:vendor_cartify/features/earnings/widgets/earnings_report_sheet.dart';
import 'package:vendor_cartify/features/earnings/widgets/earnings_summary_card.dart';
import 'package:vendor_cartify/features/earnings/widgets/settlement_history_list.dart';
import 'package:vendor_cartify/features/earnings/widgets/transaction_history_list.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  static const List<MapEntry<String, String>> _periods = [
    MapEntry('all', 'All Time'),
    MapEntry('7d', 'Last 7 Days'),
    MapEntry('30d', 'Last 30 Days'),
    MapEntry('this_month', 'This Month'),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<EarningsController>()
        ? Get.find<EarningsController>()
        : Get.put(
            EarningsController(repository: Get.find<EarningsRepository>()),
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
                  const Expanded(
                    child: Text(
                      'Earnings & Finance',
                      style: AppTextStyles.headline,
                    ),
                  ),
                  Obx(
                    () => FilledButton.tonalIcon(
                      onPressed: controller.isExporting.value
                          ? null
                          : () => _exportReport(context, controller),
                      icon: controller.isExporting.value
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Iconsax.document_download, size: 17),
                      label: const Text('Report'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Obx(() {
                final active = controller.selectedPeriod.value;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _periods.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        InkWell(
                          onTap: () => controller.setPeriod(_periods[i].key),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: active == _periods[i].key
                                  ? AppColors.primary
                                  : AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: active == _periods[i].key
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              _periods[i].value,
                              style: AppTextStyles.caption.copyWith(
                                color: active == _periods[i].key
                                    ? AppColors.white
                                    : AppColors.secondaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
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
            if (controller.isLoading.value && controller.overview.value == null) {
              return ListView(
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                children: const [
                  ShimmerBox(width: double.infinity, height: 165, radius: 16),
                  SizedBox(height: 14),
                  ShimmerBox(width: double.infinity, height: 220, radius: 16),
                  SizedBox(height: 14),
                  ShimmerBox(width: double.infinity, height: 110, radius: 14),
                ],
              );
            }

            if (controller.errorMessage.value != null &&
                controller.overview.value == null) {
              return ErrorStateWidget(
                title: 'Earnings Unavailable',
                message: controller.errorMessage.value!,
                onRetry: controller.loadEarnings,
              );
            }

            final data = controller.overview.value;
            if (data == null) {
              return const SizedBox.shrink();
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => controller.loadEarnings(isRefresh: true),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSizes.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EarningsSummaryCard(summary: data.summary),
                    const SizedBox(height: AppSizes.md),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Iconsax.shield_tick,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Server-verified financial ledger (read-only).',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    SegmentedButton<int>(
                      segments: [
                        ButtonSegment(
                          value: 0,
                          label: Text(
                            'Transactions (${data.transactions.length})',
                          ),
                        ),
                        ButtonSegment(
                          value: 1,
                          label: Text(
                            'Settlements (${data.settlements.length})',
                          ),
                        ),
                      ],
                      selected: {controller.selectedHistoryTab.value},
                      onSelectionChanged: (s) =>
                          controller.setHistoryTab(s.first),
                    ),
                    const SizedBox(height: AppSizes.md),
                    if (controller.selectedHistoryTab.value == 0)
                      TransactionHistoryList(transactions: data.transactions)
                    else
                      SettlementHistoryList(settlements: data.settlements),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _exportReport(
    BuildContext context,
    EarningsController controller,
  ) async {
    final report = await controller.exportReport();
    if (report != null && context.mounted) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cardBackground,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => EarningsReportSheet(report: report),
      );
    }
  }
}
