import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/analytics_model.dart';

class RevenueChartCard extends StatelessWidget {
  const RevenueChartCard({
    super.key,
    required this.granularity,
    required this.onGranularityChanged,
    required this.daily,
    required this.weekly,
    required this.monthly,
  });

  final int granularity;
  final ValueChanged<int> onGranularityChanged;
  final List<AnalyticsChartPointModel> daily;
  final List<AnalyticsChartPointModel> weekly;
  final List<AnalyticsChartPointModel> monthly;

  List<AnalyticsChartPointModel> get _activeSeries {
    switch (granularity) {
      case 1:
        return weekly;
      case 2:
        return monthly;
      default:
        return daily;
    }
  }

  String get _chartTitle {
    switch (granularity) {
      case 1:
        return 'Weekly Revenue Chart';
      case 2:
        return 'Monthly Revenue Chart';
      default:
        return 'Daily Sales Chart';
    }
  }

  @override
  Widget build(BuildContext context) {
    final series = _activeSeries;
    final maxRev = series.fold<double>(
      0,
      (prev, item) => math.max(prev, item.revenue),
    );
    final maxY = maxRev > 0 ? maxRev * 1.25 : 100.0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_chartTitle, style: AppTextStyles.title),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Daily')),
              ButtonSegment(value: 1, label: Text('Weekly')),
              ButtonSegment(value: 2, label: Text('Monthly')),
            ],
            selected: {granularity},
            onSelectionChanged: (s) => onGranularityChanged(s.first),
          ),
          const SizedBox(height: AppSizes.md),
          if (series.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No sales records for this period.',
                  style: AppTextStyles.caption,
                ),
              ),
            )
          else
            SizedBox(
              height: 200,
              child: granularity == 2
                  ? LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: maxY,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: maxY / 4,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.border,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: _buildTitles(series, maxY),
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(
                              series.length,
                              (i) => FlSpot(i.toDouble(), series[i].revenue),
                            ),
                            isCurved: true,
                            color: AppColors.primary,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.primary.withValues(alpha: 0.12),
                            ),
                          ),
                        ],
                      ),
                    )
                  : BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: maxY,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: maxY / 4,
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
                              final p = series[group.x.toInt()];
                              return BarTooltipItem(
                                '${p.label}\n${AppFormatters.currency(p.revenue)}\n${p.orders} orders',
                                AppTextStyles.caption.copyWith(
                                  color: AppColors.white,
                                  fontSize: 11,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: _buildTitles(series, maxY),
                        barGroups: List.generate(series.length, (index) {
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: series[index].revenue,
                                width: series.length > 10 ? 8 : 18,
                                color: granularity == 1
                                    ? AppColors.accentGreen
                                    : AppColors.primary,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: maxY,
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

  FlTitlesData _buildTitles(List<AnalyticsChartPointModel> series, double maxY) {
    final step = series.length > 10 ? (series.length / 6).ceil() : 1;
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 44,
          interval: maxY / 2,
          getTitlesWidget: (v, _) => Text(
            v == 0
                ? '₹0'
                : v >= 1000
                    ? '₹${(v / 1000).toStringAsFixed(1)}k'
                    : '₹${v.toInt()}',
            style: AppTextStyles.caption.copyWith(fontSize: 10),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, _) {
            final idx = value.toInt();
            if (idx < 0 || idx >= series.length || idx % step != 0) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                series[idx].label,
                style: AppTextStyles.caption.copyWith(fontSize: 10),
              ),
            );
          },
        ),
      ),
    );
  }
}
