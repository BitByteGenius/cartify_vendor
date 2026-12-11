import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/data/models/vendor_order_model.dart';
import 'package:vendor_cartify/features/orders/controllers/order_controller.dart';
import 'package:vendor_cartify/features/orders/widgets/order_invoice_sheet.dart';
import 'package:vendor_cartify/features/orders/widgets/order_status_badge.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.initialOrder});

  final VendorOrderModel initialOrder;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late final OrderController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<OrderController>();
    _controller.selectedOrder.value = widget.initialOrder;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.refreshOrderDetails(widget.initialOrder.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final order = _controller.selectedOrder.value ?? widget.initialOrder;
      final dateStr = order.orderDate != null
          ? DateFormat('dd MMM yyyy, hh:mm a').format(order.orderDate!.toLocal())
          : 'N/A';

      return Scaffold(
        appBar: AppBar(
          title: Text('Order ${order.shortId}'),
          actions: [
            IconButton(
              tooltip: 'View Invoice',
              onPressed: _controller.isLoadingInvoice.value
                  ? null
                  : () => _openInvoice(context, order.id),
              icon: const Icon(Iconsax.document_text),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          OrderStatusBadge(status: order.status),
                          const Spacer(),
                          Text(dateStr, style: AppTextStyles.caption),
                        ],
                      ),
                      if (order.rejectionReason.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.errorRedSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Reason: ${order.rejectionReason}',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.errorRed,
                            ),
                          ),
                        ),
                      ],
                      if (order.allowedNextStatuses.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Text('Vendor Actions', style: AppTextStyles.subtitle),
                        const SizedBox(height: 10),
                        if (order.canAccept) ...[
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: 'Accept Order',
                                  backgroundColor: AppColors.accentGreen,
                                  isLoading: _controller.isUpdating.value,
                                  onPressed: () =>
                                      _controller.acceptOrder(order.id),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppButton(
                                  label: 'Reject',
                                  isOutlined: true,
                                  foregroundColor: AppColors.errorRed,
                                  isLoading: _controller.isUpdating.value,
                                  onPressed: () =>
                                      _showRejectDialog(context, order.id),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final nextStatus in order.forwardStatuses)
                                FilledButton(
                                  onPressed: _controller.isUpdating.value
                                      ? null
                                      : () => _controller.updateOrderStatus(
                                            order.id,
                                            nextStatus,
                                          ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: orderStatusColor(nextStatus),
                                  ),
                                  child: Text(
                                    'Mark ${orderStatusLabel(nextStatus)}',
                                  ),
                                ),
                              if (order.canReject)
                                OutlinedButton(
                                  onPressed: _controller.isUpdating.value
                                      ? null
                                      : () =>
                                          _showRejectDialog(context, order.id),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.errorRed,
                                  ),
                                  child: const Text('Cancel Order'),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Customer & Delivery',
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(label: 'Name', value: order.customer.name),
                      if (order.customer.phone.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _InfoRow(label: 'Phone', value: order.customer.phone),
                      ],
                      if (order.customer.email.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        _InfoRow(label: 'Email', value: order.customer.email),
                      ],
                      const SizedBox(height: 6),
                      _InfoRow(
                        label: 'Address',
                        value: order.address?.fullAddress ??
                            'No delivery address attached',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ordered Products (${order.items.length})',
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: 10),
                      if (order.items.isEmpty)
                        const Text(
                          'No line-item breakdown attached to this order.',
                          style: AppTextStyles.caption,
                        )
                      else
                        for (var i = 0; i < order.items.length; i++) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.items[i].title,
                                      style: AppTextStyles.subtitle
                                          .copyWith(fontSize: 13),
                                    ),
                                    Text(
                                      'Qty: ${order.items[i].quantity} × ${AppFormatters.currency(order.items[i].price)}',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                AppFormatters.currency(
                                  order.items[i].lineTotal,
                                ),
                                style: AppTextStyles.subtitle
                                    .copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                          if (i != order.items.length - 1)
                            const Divider(height: 16),
                        ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment & Totals',
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        label: 'Subtotal',
                        value: AppFormatters.currency(order.subtotal),
                      ),
                      const SizedBox(height: 6),
                      _InfoRow(
                        label: 'Discounts',
                        value:
                            '-${AppFormatters.currency(order.discountAmount)}',
                      ),
                      const SizedBox(height: 6),
                      _InfoRow(
                        label: 'Delivery Charges',
                        value: AppFormatters.currency(order.deliveryCharge),
                      ),
                      const Divider(height: 18),
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Total Amount', style: AppTextStyles.title),
                          ),
                          Text(
                            AppFormatters.currency(order.totalAmount),
                            style: AppTextStyles.title.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            'Method: ${order.paymentMethod}',
                            style: AppTextStyles.caption,
                          ),
                          const Spacer(),
                          PaymentStatusBadge(paymentStatus: order.paymentStatus),
                        ],
                      ),
                    ],
                  ),
                ),
                if (order.timeline.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Order Timeline', style: AppTextStyles.title),
                        const SizedBox(height: 12),
                        for (var i = 0; i < order.timeline.length; i++) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: orderStatusColor(
                                    order.timeline[i].status,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      orderStatusLabel(order.timeline[i].status),
                                      style: AppTextStyles.subtitle
                                          .copyWith(fontSize: 13),
                                    ),
                                    if (order.timeline[i].note.isNotEmpty)
                                      Text(
                                        order.timeline[i].note,
                                        style: AppTextStyles.caption,
                                      ),
                                    if (order.timeline[i].timestamp != null)
                                      Text(
                                        DateFormat('dd MMM, hh:mm a').format(
                                          order.timeline[i].timestamp!.toLocal(),
                                        ),
                                        style: AppTextStyles.caption.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (i != order.timeline.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSizes.md),
                AppButton(
                  label: 'View / Print Invoice',
                  icon: Iconsax.document_download,
                  isOutlined: true,
                  isLoading: _controller.isLoadingInvoice.value,
                  onPressed: () => _openInvoice(context, order.id),
                ),
                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        ),
      );
    });
  }

  Future<void> _openInvoice(BuildContext context, String orderId) async {
    final invoice = await _controller.loadInvoice(orderId);
    if (invoice != null && context.mounted) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.cardBackground,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => OrderInvoiceSheet(invoice: invoice),
      );
    }
  }

  Future<void> _showRejectDialog(BuildContext context, String orderId) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectOrderDialog(),
    );
    if (reason != null && reason.isNotEmpty) {
      await _controller.rejectOrder(orderId, reason);
    }
  }
}

class _RejectOrderDialog extends StatefulWidget {
  const _RejectOrderDialog();

  @override
  State<_RejectOrderDialog> createState() => _RejectOrderDialogState();
}

class _RejectOrderDialogState extends State<_RejectOrderDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject / Cancel Order'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reasonController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Reason',
            hintText: 'e.g. Item out of stock or delivery unavailable',
          ),
          validator: (v) {
            if (v == null || v.trim().length < 3) {
              return 'Please enter at least 3 characters';
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.errorRed),
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(_reasonController.text.trim());
            }
          },
          child: const Text('Confirm Reject'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(label, style: AppTextStyles.caption),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.subtitle.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
