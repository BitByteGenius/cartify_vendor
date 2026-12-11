import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/empty_state_widget.dart';
import 'package:vendor_cartify/data/models/earnings_model.dart';

class TransactionHistoryList extends StatelessWidget {
  const TransactionHistoryList({super.key, required this.transactions});

  final List<FinancialTransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const EmptyStateWidget(
        icon: Iconsax.receipt_2,
        title: 'No Transactions Yet',
        message:
            'Order credits, commissions, and refunds for your city will appear here.',
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, index) {
        final tx = transactions[index];
        final isRefund = tx.type == 'refund';
        final statusColor = tx.status == 'completed'
            ? AppColors.accentGreen
            : tx.status == 'refunded'
                ? AppColors.errorRed
                : AppColors.warningOrange;
        final dateText = tx.transactionDate != null
            ? DateFormat('dd MMM yyyy, hh:mm a')
                .format(tx.transactionDate!.toLocal())
            : 'N/A';

        return AppCard(
          padding: const EdgeInsets.all(14),
          radius: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: (isRefund ? AppColors.errorRed : AppColors.primary)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isRefund ? Iconsax.money_send : Iconsax.money_recive,
                  size: 18,
                  color: isRefund ? AppColors.errorRed : AppColors.primary,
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
                          '${tx.displayType} • ${tx.shortOrderId}',
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isRefund
                              ? '-${AppFormatters.currency(tx.amount)}'
                              : AppFormatters.currency(tx.netAmount),
                          style: AppTextStyles.title.copyWith(
                            fontSize: 14,
                            color: isRefund
                                ? AppColors.errorRed
                                : AppColors.accentGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(dateText, style: AppTextStyles.caption),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Gross ${AppFormatters.currency(tx.amount)} • Fee ${AppFormatters.currency(tx.commissionAmount)}',
                          style: AppTextStyles.caption.copyWith(fontSize: 11),
                        ),
                        const Spacer(),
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
                            tx.status.toUpperCase(),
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
