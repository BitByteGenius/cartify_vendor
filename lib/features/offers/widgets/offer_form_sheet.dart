import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/data/models/offer_model.dart';
import 'package:vendor_cartify/features/offers/controllers/offer_controller.dart';

class OfferFormSheet extends StatefulWidget {
  const OfferFormSheet({super.key, required this.offer});

  final ProductOfferModel offer;

  @override
  State<OfferFormSheet> createState() => _OfferFormSheetState();
}

class _OfferFormSheetState extends State<OfferFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _valueController;
  late String _discountType;
  DateTime? _startDate;
  DateTime? _endDate;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _discountType = widget.offer.discountType == 'fixed'
        ? 'fixed'
        : 'percentage';
    _valueController = TextEditingController(
      text: widget.offer.discountValue > 0
          ? widget.offer.discountValue.toStringAsFixed(0)
          : '10',
    );
    _startDate = widget.offer.startDate;
    _endDate = widget.offer.endDate;
    _isActive = widget.offer.hasConfiguredDiscount ? widget.offer.isActive : true;
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  double get _previewPrice {
    final val = double.tryParse(_valueController.text.trim()) ?? 0;
    if (val <= 0) return widget.offer.mrp;
    if (_discountType == 'percentage') {
      return (widget.offer.mrp * (1 - val / 100)).clamp(0, widget.offer.mrp);
    }
    return (widget.offer.mrp - val).clamp(0, widget.offer.mrp);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = Get.find<OfferController>();
    final ok = await controller.saveOffer(
      productId: widget.offer.productId,
      discountType: _discountType,
      discountValue: double.parse(_valueController.text.trim()),
      startDate: _startDate,
      endDate: _endDate,
      isActive: _isActive,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OfferController>();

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
              Text('Product Discount', style: AppTextStyles.headline),
              Text(
                '${widget.offer.title} (MRP ${AppFormatters.currency(widget.offer.mrp)})',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSizes.md),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'percentage', label: Text('Percentage (%)')),
                  ButtonSegment(value: 'fixed', label: Text('Flat Off (₹)')),
                ],
                selected: {_discountType},
                onSelectionChanged: (s) {
                  setState(() => _discountType = s.first);
                },
              ),
              const SizedBox(height: AppSizes.md),
              TextFormField(
                controller: _valueController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: _discountType == 'percentage'
                      ? 'Discount Percentage (%)'
                      : 'Discount Amount (₹)',
                ),
                validator: (v) {
                  final val = double.tryParse(v?.trim() ?? '');
                  if (val == null || val <= 0) {
                    return 'Enter a value greater than 0';
                  }
                  if (_discountType == 'percentage' && val > 95) {
                    return 'Max percentage is 95%';
                  }
                  if (_discountType == 'fixed' && val >= widget.offer.mrp) {
                    return 'Must be less than MRP';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'New Selling Price: ${AppFormatters.currency(_previewPrice)}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.accentGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isStart: true),
                      child: Text(
                        _startDate != null
                            ? 'Start: ${DateFormat('dd MMM').format(_startDate!)}'
                            : 'Schedule Start',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isStart: false),
                      child: Text(
                        _endDate != null
                            ? 'Expiry: ${DateFormat('dd MMM').format(_endDate!)}'
                            : 'Set Expiry',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Activate Discount'),
                value: _isActive,
                activeThumbColor: AppColors.accentGreen,
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: AppSizes.md),
              Obx(
                () => AppButton(
                  label: 'Save Product Discount',
                  isLoading: controller.isSaving.value,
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
