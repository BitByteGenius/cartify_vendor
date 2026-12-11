import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/features/inventory/controllers/inventory_controller.dart';

class StockAdjustmentSheet extends StatefulWidget {
  const StockAdjustmentSheet({super.key, required this.product});

  final VendorProductModel product;

  @override
  State<StockAdjustmentSheet> createState() => _StockAdjustmentSheetState();
}

class _StockAdjustmentSheetState extends State<StockAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String _mode = 'adjust'; // adjust or set
  String _type = 'restock';

  @override
  void initState() {
    super.initState();
    _qtyController.text = '10';
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int? get _previewStock {
    final parsed = int.tryParse(_qtyController.text.trim());
    if (parsed == null) return null;
    if (_mode == 'set') return parsed;
    return widget.product.stock + parsed;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final value = int.parse(_qtyController.text.trim());
    final controller = Get.find<InventoryController>();

    final success = await controller.adjustStock(
      product: widget.product,
      mode: _mode,
      stock: _mode == 'set' ? value : null,
      delta: _mode == 'adjust' ? value : null,
      type: _type,
      reason: _type,
      note: _noteController.text.trim(),
    );

    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InventoryController>();
    final preview = _previewStock;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.screenPadding,
        right: AppSizes.screenPadding,
        top: AppSizes.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Update Stock', style: AppTextStyles.headline),
              const SizedBox(height: 2),
              Text(
                '${widget.product.title} (Current: ${widget.product.stock} ${widget.product.unit})',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSizes.md),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'adjust', label: Text('Adjust (+/-)')),
                  ButtonSegment(value: 'set', label: Text('Set Exact')),
                ],
                selected: {_mode},
                onSelectionChanged: (sel) {
                  setState(() {
                    _mode = sel.first;
                    if (_mode == 'set') {
                      _type = 'manual_set';
                      _qtyController.text = widget.product.stock.toString();
                    } else {
                      _type = 'restock';
                      _qtyController.text = '10';
                    }
                  });
                },
              ),
              const SizedBox(height: AppSizes.md),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Movement Reason'),
                items: const [
                  DropdownMenuItem(value: 'restock', child: Text('Restock (+)' )),
                  DropdownMenuItem(
                    value: 'manual_set',
                    child: Text('Manual Audit Set'),
                  ),
                  DropdownMenuItem(
                    value: 'adjustment',
                    child: Text('Stock Adjustment'),
                  ),
                  DropdownMenuItem(value: 'damaged', child: Text('Damaged (-)' )),
                  DropdownMenuItem(value: 'expired', child: Text('Expired (-)' )),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
              ),
              const SizedBox(height: AppSizes.md),
              TextFormField(
                controller: _qtyController,
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: _mode == 'set'
                      ? 'New Stock Quantity'
                      : 'Quantity Change (e.g. 10 or -3)',
                ),
                validator: (v) {
                  final val = int.tryParse(v?.trim() ?? '');
                  if (val == null) return 'Enter a valid whole number';
                  if (_mode == 'set' && val < 0) {
                    return 'Stock cannot be negative';
                  }
                  if (_mode == 'adjust' && val == 0) {
                    return 'Change cannot be zero';
                  }
                  if (_mode == 'adjust' && widget.product.stock + val < 0) {
                    return 'Resulting stock cannot be below 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              if (preview != null)
                Text(
                  'Resulting stock: ${preview < 0 ? 0 : preview} ${widget.product.unit}',
                  style: AppTextStyles.caption.copyWith(
                    color: preview < 0 ? AppColors.errorRed : AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: AppSizes.md),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (Optional)',
                  hintText: 'Supplier batch or audit remark',
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              Obx(
                () => AppButton(
                  label: 'Save Stock Update',
                  isLoading: controller.isAdjusting.value,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
