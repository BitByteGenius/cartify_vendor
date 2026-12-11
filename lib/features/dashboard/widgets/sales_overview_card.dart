import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/dashboard_model.dart';
import 'package:vendor_cartify/features/dashboard/controllers/dashboard_controller.dart';

class SalesOverviewCard extends StatelessWidget {
  const SalesOverviewCard({
    super.key,
    required this.salesOverview,
    required this.selectedPeriod,
    required this.onSelectPeriod,
  });

  final SalesOverviewModel salesOverview;
  final SalesPeriod selectedPeriod;
  final ValueChanged<SalesPeriod> onSelectPeriod;

  double get _selectedAmount {
    switch (selectedPeriod) {
      case SalesPeriod.daily:
        return salesOverview.daily;
      case SalesPeriod.weekly:
        return salesOverview.weekly;
      case SalesPeriod.monthly:
        return salesOverview.monthly;
      case SalesPeriod.yearly:
        return salesOverview.yearly;
    }
  }

  String get _selectedLabel {
    switch (selectedPeriod) {
      case SalesPeriod.daily:
        return "Today's Sales";
      case SalesPeriod.weekly:
        return 'Last 7 Days Sales';
      case SalesPeriod.monthly:
        return 'This Month Sales';
      case SalesPeriod.yearly:
        return 'This Year Sales';
    }
  }

  @override
  Widget build(BuildContext context) {
    final series = salesOverview.dailySeries;
    final maxRevenue = series.fold<double>(
      0,
      (prev, item) => math.max(prev, item.revenue),
    );
    final chartMaxY = maxRevenue > 0 ? maxRevenue * 1.25 : 100.0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Sales Overview', style: AppTextStyles.title),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _PeriodChip(
                  label: 'Daily',
                  selected: selectedPeriod == SalesPeriod.daily,
                  onTap: () => onSelectPeriod(SalesPeriod.daily),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Weekly',
                  selected: selectedPeriod == SalesPeriod.weekly,
                  onTap: () => onSelectPeriod(SalesPeriod.weekly),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Monthly',
                  selected: selectedPeriod == SalesPeriod.monthly,
                  onTap: () => onSelectPeriod(SalesPeriod.monthly),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Yearly',
                  selected: selectedPeriod == SalesPeriod.yearly,
                  onTap: () => onSelectPeriod(SalesPeriod.yearly),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),
          Text(_selectedLabel, style: AppTextStyles.caption),
          const SizedBox(height: 2),
          Text(
            AppFormatters.currency(_selectedAmount),
            style: AppTextStyles.display.copyWith(
              color: AppColors.primary,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: AppSizes.md),
          if (series.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No recent sales data available yet.',
                  style: AppTextStyles.caption,
                ),
              ),
            )
          else
            SizedBox(
              height: 185,
              child: BarChart(
                BarChartData(
                  maxY: chartMaxY,
                  minY: 0,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: chartMaxY / 4,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.darkNavy,
                      getTooltipItem: (group, _, rod, _) {
                        final point = series[group.x.toInt()];
                        return BarTooltipItem(
                          '${point.label}\n${AppFormatters.currency(point.revenue)}\n${point.orders} orders',
                          AppTextStyles.caption.copyWith(
                            color: AppColors.white,
                            fontSize: 11,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 44,
                        interval: chartMaxY / 2,
                        getTitlesWidget: (value, _) => Text(
                          value == 0
                              ? '₹0'
                              : value >= 1000
                                  ? '₹${(value / 1000).toStringAsFixed(1)}k'
                                  : '₹${value.toInt()}',
                          style: AppTextStyles.caption.copyWith(fontSize: 10),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= series.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              series[idx].label,
                              style: AppTextStyles.caption.copyWith(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(series.length, (index) {
                    final point = series[index];
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: point.revenue,
                          width: 18,
                          color: AppColors.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: chartMaxY,
                            color: AppColors.surfaceSubtle,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceSubtle,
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
