import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/analytics_model.dart';

class CategorySalesCard extends StatelessWidget {
  const CategorySalesCard({super.key, required this.categories});

  final List<CategorySalesModel> categories;

  static const List<Color> _palette = [
    AppColors.primary,
    AppColors.accentGreen,
    AppColors.warningOrange,
    AppColors.darkNavy,
    Color(0xFF0284C7),
    Color(0xFF7C3AED),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Category-wise Sales', style: AppTextStyles.title),
          const SizedBox(height: 12),
          if (categories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No category sales recorded in this range.',
                  style: AppTextStyles.caption,
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 165,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 36,
                  sections: List.generate(categories.length, (i) {
                    final item = categories[i];
                    final color = _palette[i % _palette.length];
                    return PieChartSectionData(
                      color: color,
                      value: item.revenue > 0 ? item.revenue : 1,
                      title: '${item.percentage.toStringAsFixed(0)}%',
                      radius: 46,
                      titleStyle: AppTextStyles.caption.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < categories.length; i++) ...[
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _palette[i % _palette.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${categories[i].categoryName} (${categories[i].unitsSold} sold)',
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                    ),
                  ),
                  Text(
                    AppFormatters.currency(categories[i].revenue),
                    style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                  ),
                ],
              ),
              if (i != categories.length - 1) const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}
