import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/data/models/earnings_model.dart';

class SettlementHistoryList extends StatelessWidget {
  const SettlementHistoryList({super.key, required this.settlements});

  final List<SettlementRecordModel> settlements;

  @override
  Widget build(BuildContext context) {
    if (settlements.isEmpty) {
      return const EmptyStateWidget(
        icon: Iconsax.bank,
        title: 'No Settlements Yet',
        message:
            'Payout settlements processed by the marketplace will appear here.',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: settlements.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final s = settlements[index];
        final statusColor = s.status == 'paid'
            ? AppColors.accentGreen
            : s.status == 'failed'
                ? AppColors.errorRed
                : AppColors.warningOrange;
        final dateText = s.settlementDate != null
            ? DateFormat('dd MMM yyyy').format(s.settlementDate!.toLocal())
            : 'N/A';

        return AppCard(
          padding: const EdgeInsets.all(14),
          radius: 14,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.accentGreenSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Iconsax.bank,
                  size: 18,
                  color: AppColors.accentGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          s.settlementNumber,
                          style: AppTextStyles.subtitle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          AppFormatters.currency(s.amount),
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.darkNavy,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$dateText • ${s.paymentMethod}${s.referenceId.isNotEmpty ? ' (${s.referenceId})' : ''}',
                            style: AppTextStyles.caption.copyWith(fontSize: 11),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.status.toUpperCase(),
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 10,
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
