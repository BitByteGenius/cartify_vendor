import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/formatters.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';

class ProductVariationsSection extends StatelessWidget {
  const ProductVariationsSection({
    super.key,
    required this.attributes,
    required this.variations,
    required this.availableImages,
    required this.onAttributesChanged,
    required this.onVariationsChanged,
  });

  final List<VendorProductAttributeModel> attributes;
  final List<VendorProductVariationModel> variations;
  final List<String> availableImages;
  final ValueChanged<List<VendorProductAttributeModel>> onAttributesChanged;
  final ValueChanged<List<VendorProductVariationModel>> onVariationsChanged;

  void _addPackSizePreset() {
    const preset = VendorProductAttributeModel(
      name: 'Pack Size',
      values: ['500g', '1kg', '2kg'],
    );
    final nextAttrs = [
      ...attributes.where((a) => a.name.toLowerCase() != 'pack size'),
      preset,
    ];
    onAttributesChanged(nextAttrs);
    _generateFromAttributes(nextAttrs);
  }

  void _generateFromAttributes(List<VendorProductAttributeModel> attrs) {
    final valid = attrs.where((a) => a.name.isNotEmpty && a.values.isNotEmpty).toList();
    if (valid.isEmpty) return;

    var combos = <Map<String, String>>[{}];
    for (final attr in valid) {
      final expanded = <Map<String, String>>[];
      for (final base in combos) {
        for (final val in attr.values) {
          expanded.add({...base, attr.name: val});
        }
      }
      combos = expanded;
    }

    final existingByKey = <String, VendorProductVariationModel>{
      for (final v in variations)
        _comboKey(v.attributeValues): v,
    };

    final nextVariations = <VendorProductVariationModel>[];
    for (var i = 0; i < combos.length; i++) {
      final combo = combos[i];
      final key = _comboKey(combo);
      final prev = existingByKey[key];
      if (prev != null) {
        nextVariations.add(prev);
      } else {
        nextVariations.add(
          VendorProductVariationModel(
            id: 'var-${DateTime.now().millisecondsSinceEpoch}-$i',
            price: 100,
            salePrice: 0,
            stock: 10,
            image: availableImages.isNotEmpty ? availableImages.first : '',
            attributeValues: combo,
          ),
        );
      }
    }
    onVariationsChanged(nextVariations);
  }

  String _comboKey(Map<String, String> attrs) {
    final keys = attrs.keys.toList()..sort();
    return keys.map((k) => '$k=${attrs[k]}').join('|');
  }

  Future<void> _showAddAttributeDialog(BuildContext context) async {
    final result = await showDialog<VendorProductAttributeModel>(
      context: context,
      builder: (_) => const _AttributeDialog(),
    );
    if (result == null) return;
    final next = [
      ...attributes.where(
        (a) => a.name.toLowerCase() != result.name.toLowerCase(),
      ),
      result,
    ];
    onAttributesChanged(next);
  }

  Future<void> _showVariationDialog(
    BuildContext context, {
    VendorProductVariationModel? existing,
    int? index,
  }) async {
    final result = await showDialog<VendorProductVariationModel>(
      context: context,
      builder: (_) => _VariationDialog(
        existing: existing,
        attributes: attributes,
        availableImages: availableImages,
      ),
    );
    if (result == null) return;
    final next = List<VendorProductVariationModel>.from(variations);
    if (index != null && index >= 0 && index < next.length) {
      next[index] = result;
    } else {
      next.add(result);
    }
    onVariationsChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final totalVarStock = variations.fold<int>(0, (sum, v) => sum + v.stock);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Attributes & Pack Variations',
                style: AppTextStyles.title,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${variations.length} variants · $totalVarStock stock',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Define Cartify variant chips (e.g. Pack Size: 500g, 1kg, 2kg) with per-pack MRP, selling price, SKU, and stock.',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSizes.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _addPackSizePreset,
              icon: const Icon(Iconsax.flash_1, size: 16),
              label: const Text('Preset: Pack Size'),
            ),
            OutlinedButton.icon(
              onPressed: () => _showAddAttributeDialog(context),
              icon: const Icon(Iconsax.add, size: 16),
              label: const Text('Add Attribute'),
            ),
            if (attributes.isNotEmpty)
              FilledButton.tonalIcon(
                onPressed: () => _generateFromAttributes(attributes),
                icon: const Icon(Iconsax.refresh, size: 16),
                label: const Text('Generate Variations'),
              ),
          ],
        ),
        if (attributes.isNotEmpty) ...[
          const SizedBox(height: AppSizes.md),
          ...attributes.asMap().entries.map((entry) {
            final idx = entry.key;
            final attr = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(attr.name, style: AppTextStyles.subtitle),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: attr.values
                              .map(
                                (val) => Chip(
                                  label: Text(
                                    val,
                                    style: AppTextStyles.caption,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove attribute',
                    onPressed: () {
                      final next = List<VendorProductAttributeModel>.from(
                        attributes,
                      )..removeAt(idx);
                      onAttributesChanged(next);
                    },
                    icon: const Icon(
                      Iconsax.trash,
                      size: 18,
                      color: AppColors.errorRed,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
        const SizedBox(height: AppSizes.sm),
        Row(
          children: [
            const Expanded(
              child: Text('Variations List', style: AppTextStyles.subtitle),
            ),
            TextButton.icon(
              onPressed: () => _showVariationDialog(context),
              icon: const Icon(Iconsax.add_circle, size: 16),
              label: const Text('Add Variant'),
            ),
          ],
        ),
        if (variations.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'No variations yet. Tap "Preset: Pack Size" or "Add Variant" to create pack options.',
              style: AppTextStyles.caption,
            ),
          )
        else
          ...variations.asMap().entries.map((entry) {
            final idx = entry.key;
            final v = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          v.attributeSummary.isNotEmpty
                              ? v.attributeSummary
                              : 'Variant #${idx + 1}',
                          style: AppTextStyles.subtitle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          children: [
                            Text(
                              AppFormatters.currency(v.effectivePrice),
                              style: AppTextStyles.subtitle.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (v.hasDiscount)
                              Text(
                                AppFormatters.currency(v.price),
                                style: AppTextStyles.caption.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            Text(
                              'Stock: ${v.stock}',
                              style: AppTextStyles.caption,
                            ),
                            if (v.sku.isNotEmpty)
                              Text(
                                'SKU: ${v.sku}',
                                style: AppTextStyles.caption,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit variant',
                    onPressed: () => _showVariationDialog(
                      context,
                      existing: v,
                      index: idx,
                    ),
                    icon: const Icon(Iconsax.edit_2, size: 18),
                  ),
                  IconButton(
                    tooltip: 'Delete variant',
                    onPressed: () {
                      final next = List<VendorProductVariationModel>.from(
                        variations,
                      )..removeAt(idx);
                      onVariationsChanged(next);
                    },
                    icon: const Icon(
                      Iconsax.trash,
                      size: 18,
                      color: AppColors.errorRed,
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _AttributeDialog extends StatefulWidget {
  const _AttributeDialog();

  @override
  State<_AttributeDialog> createState() => _AttributeDialogState();
}

class _AttributeDialogState extends State<_AttributeDialog> {
  final _nameCtrl = TextEditingController();
  final _valuesCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valuesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Product Attribute'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Attribute Name',
              hintText: 'e.g. Pack Size, Weight, Flavor',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _valuesCtrl,
            decoration: const InputDecoration(
              labelText: 'Values (comma-separated)',
              hintText: 'e.g. 250g, 500g, 1kg',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            final values = _valuesCtrl.text
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();
            if (name.isEmpty || values.isEmpty) return;
            Navigator.of(context).pop(
              VendorProductAttributeModel(name: name, values: values),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _VariationDialog extends StatefulWidget {
  const _VariationDialog({
    this.existing,
    required this.attributes,
    required this.availableImages,
  });

  final VendorProductVariationModel? existing;
  final List<VendorProductAttributeModel> attributes;
  final List<String> availableImages;

  @override
  State<_VariationDialog> createState() => _VariationDialogState();
}

class _VariationDialogState extends State<_VariationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _mrpCtrl;
  late final TextEditingController _saleCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _descCtrl;
  late String _selectedImage;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final initialLabel = e != null && e.attributeValues.isNotEmpty
        ? e.attributeValues.entries.map((entry) => '${entry.key}: ${entry.value}').join(', ')
        : '';
    _labelCtrl = TextEditingController(text: initialLabel);
    _skuCtrl = TextEditingController(text: e?.sku ?? '');
    _mrpCtrl = TextEditingController(
      text: e != null ? e.price.toStringAsFixed(0) : '',
    );
    _saleCtrl = TextEditingController(
      text: e != null && e.salePrice > 0 ? e.salePrice.toStringAsFixed(0) : '',
    );
    _stockCtrl = TextEditingController(
      text: e != null ? e.stock.toString() : '10',
    );
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _selectedImage = e?.image ??
        (widget.availableImages.isNotEmpty ? widget.availableImages.first : '');
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _skuCtrl.dispose();
    _mrpCtrl.dispose();
    _saleCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Map<String, String> _parseLabel() {
    final map = <String, String>{};
    final parts = _labelCtrl.text.split(',');
    for (final part in parts) {
      final idx = part.indexOf(':');
      if (idx > 0) {
        final k = part.substring(0, idx).trim();
        final v = part.substring(idx + 1).trim();
        if (k.isNotEmpty && v.isNotEmpty) map[k] = v;
      }
    }
    if (map.isEmpty && _labelCtrl.text.trim().isNotEmpty) {
      final fallbackName = widget.attributes.isNotEmpty
          ? widget.attributes.first.name
          : 'Pack Size';
      map[fallbackName] = _labelCtrl.text.trim();
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing != null ? 'Edit Variant' : 'Add Variant'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _labelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Variant Label (e.g. Pack Size: 500g)',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _skuCtrl,
                decoration: const InputDecoration(labelText: 'Variant SKU'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _mrpCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'MRP (₹)'),
                      validator: (v) {
                        final p = double.tryParse(v?.trim() ?? '');
                        if (p == null || p < 0) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _saleCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Sale Price (₹)'),
                      validator: (v) {
                        final raw = v?.trim() ?? '';
                        if (raw.isEmpty) return null;
                        final sale = double.tryParse(raw);
                        final mrp =
                            double.tryParse(_mrpCtrl.text.trim()) ?? 0;
                        if (sale == null || sale < 0 || sale > mrp) {
                          return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock'),
                validator: (v) {
                  final s = int.tryParse(v?.trim() ?? '');
                  if (s == null || s < 0) return 'Invalid';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Variant Description (Optional)',
                ),
              ),
              if (widget.availableImages.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: widget.availableImages.contains(_selectedImage)
                      ? _selectedImage
                      : '',
                  decoration: const InputDecoration(labelText: 'Variant Image'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Default')),
                    ...widget.availableImages.asMap().entries.map(
                          (entry) => DropdownMenuItem(
                            value: entry.value,
                            child: Text('Image #${entry.key + 1}'),
                          ),
                        ),
                  ],
                  onChanged: (v) => setState(() => _selectedImage = v ?? ''),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final mrp = double.parse(_mrpCtrl.text.trim());
            final saleRaw = _saleCtrl.text.trim();
            final sale = saleRaw.isEmpty ? 0.0 : double.parse(saleRaw);
            Navigator.of(context).pop(
              VendorProductVariationModel(
                id: widget.existing?.id ??
                    'var-${DateTime.now().millisecondsSinceEpoch}',
                sku: _skuCtrl.text.trim(),
                image: _selectedImage,
                description: _descCtrl.text.trim(),
                price: mrp,
                salePrice: sale < mrp ? sale : 0.0,
                stock: int.parse(_stockCtrl.text.trim()),
                attributeValues: _parseLabel(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
