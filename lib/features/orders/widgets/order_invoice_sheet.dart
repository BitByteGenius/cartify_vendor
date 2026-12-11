import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';

class OrderInvoiceSheet extends StatelessWidget {
  const OrderInvoiceSheet({super.key, required this.invoice});

  final OrderInvoiceModel invoice;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Invoice ${invoice.invoiceNumber}',
                          style: AppTextStyles.headline,
                        ),
                        Text(
                          '${invoice.vendorBusinessName} • ${invoice.vendorCity}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(height: 24),
              Text('Billed To: ${invoice.customerName}', style: AppTextStyles.subtitle),
              if (invoice.deliveryAddress != null) ...[
                const SizedBox(height: 2),
                Text(
                  invoice.deliveryAddress!.fullAddress,
                  style: AppTextStyles.caption,
                ),
              ],
              const SizedBox(height: 14),
              if (invoice.items.isNotEmpty) ...[
                const Text('Line Items', style: AppTextStyles.subtitle),
                const SizedBox(height: 8),
                for (final item in invoice.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.title} × ${item.quantity}',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.primaryText,
                            ),
                          ),
                        ),
                        Text(
                          AppFormatters.currency(item.lineTotal),
                          style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 20),
              ],
              _AmountRow(
                label: 'Subtotal',
                value: AppFormatters.currency(invoice.subtotal),
              ),
              const SizedBox(height: 4),
              _AmountRow(
                label: 'Discounts',
                value: '-${AppFormatters.currency(invoice.discountAmount)}',
              ),
              const SizedBox(height: 4),
              _AmountRow(
                label: 'Delivery Charges',
                value: AppFormatters.currency(invoice.deliveryCharge),
              ),
              const Divider(height: 18),
              _AmountRow(
                label: 'Grand Total',
                value: AppFormatters.currency(invoice.totalAmount),
                isBold: true,
              ),
              const SizedBox(height: 8),
              Text(
                'Payment: ${invoice.paymentMethod} (${invoice.paymentStatus.toUpperCase()})',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSizes.lg),
              AppButton(
                label: 'Copy Invoice Summary',
                icon: Iconsax.copy,
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: invoice.toPlainText()),
                  );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Invoice summary copied to clipboard.'),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: isBold ? AppTextStyles.title : AppTextStyles.caption,
          ),
        ),
        Text(
          value,
          style: isBold
              ? AppTextStyles.title.copyWith(color: AppColors.primary)
              : AppTextStyles.subtitle.copyWith(fontSize: 13),
        ),
      ],
    );
  }
}
