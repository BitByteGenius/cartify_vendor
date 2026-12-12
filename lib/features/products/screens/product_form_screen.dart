import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/validators.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/app_text_field.dart';
import 'package:vendor_cartify/data/models/vendor_product_model.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/products/controllers/product_controller.dart';
import 'package:vendor_cartify/features/products/widgets/product_image_manager.dart';
import 'package:vendor_cartify/features/products/widgets/product_variations_section.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.existingProduct});

  final VendorProductModel? existingProduct;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  static const List<String> _units = [
    'piece',
    'kg',
    'gram',
    'litre',
    'ml',
    'pack',
    'dozen',
  ];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _skuController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _mrpController;
  late final TextEditingController _sellingPriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _brandNameController;
  late final TextEditingController _brandLogoController;

  late String _selectedCategoryId;
  late String _selectedSubcategoryId;
  late String _selectedUnit;
  late bool _isActive;
  late bool _isFeatured;
  late bool _isVariable;
  late List<String> _images;
  late String _primaryImage;
  late List<VendorProductAttributeModel> _attributes;
  late List<VendorProductVariationModel> _variations;

  bool get _isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    final storeVendor = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().currentVendor.value
        : null;

    _titleController = TextEditingController(text: existing?.title ?? '');
    _skuController = TextEditingController(text: existing?.sku ?? '');
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _mrpController = TextEditingController(
      text: existing != null ? existing.mrp.toStringAsFixed(0) : '',
    );
    _sellingPriceController = TextEditingController(
      text: existing != null
          ? existing.effectiveSellingPrice.toStringAsFixed(0)
          : '',
    );
    _stockController = TextEditingController(
      text: existing != null ? existing.stock.toString() : '',
    );
    _thresholdController = TextEditingController(
      text: existing != null ? existing.lowStockThreshold.toString() : '10',
    );
    _brandNameController = TextEditingController(
      text: existing?.brand?.name ??
          storeVendor?.displayBusinessName ??
          '',
    );
    _brandLogoController = TextEditingController(
      text: existing?.brand?.image ??
          storeVendor?.vendorProfile?.businessLogo ??
          '',
    );

    _selectedCategoryId = existing?.categoryId ?? '';
    _selectedSubcategoryId = existing?.subcategoryId ?? '';
    _selectedUnit = _units.contains(existing?.unit) ? existing!.unit : 'piece';
    _isActive = existing?.isActive ?? true;
    _isFeatured = existing?.isFeatured ?? false;
    _isVariable = existing?.isVariableProduct ?? false;
    _images = List<String>.from(existing?.images ?? const []);
    _primaryImage = existing?.thumbnail ?? (_images.isNotEmpty ? _images.first : '');
    _attributes = List<VendorProductAttributeModel>.from(
      existing?.productAttributes ?? const [],
    );
    _variations = List<VendorProductVariationModel>.from(
      existing?.productVariations ?? const [],
    );

    final controller = Get.find<ProductController>();
    if (controller.categories.isEmpty) {
      controller.loadCategories();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _skuController.dispose();
    _descriptionController.dispose();
    _mrpController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _thresholdController.dispose();
    _brandNameController.dispose();
    _brandLogoController.dispose();
    super.dispose();
  }

  int get _calculatedDiscountPercent {
    final mrp = double.tryParse(_mrpController.text.trim()) ?? 0;
    final selling = double.tryParse(_sellingPriceController.text.trim()) ?? 0;
    if (mrp <= 0 || selling <= 0 || selling >= mrp) return 0;
    return (((mrp - selling) / mrp) * 100).round();
  }

  Future<void> _pickAndUploadImages() async {
    final picked = await _picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );
    if (picked.isEmpty) return;

    final controller = Get.find<ProductController>();
    final uploadedUrls =
        await controller.uploadImages(picked.map((x) => x.path).toList());
    if (uploadedUrls.isEmpty) return;

    setState(() {
      for (final url in uploadedUrls) {
        if (!_images.contains(url)) {
          _images.add(url);
        }
      }
      if (_primaryImage.isEmpty && _images.isNotEmpty) {
        _primaryImage = _images.first;
      }
    });
  }

  void _syncSummaryFromVariations() {
    if (!_isVariable || _variations.isEmpty) return;
    final totalStock = _variations.fold<int>(0, (s, v) => s + v.stock);
    final prices = _variations.map((v) => v.price).toList()..sort();
    final minPrice = prices.first;
    final sales =
        _variations.where((v) => v.hasDiscount).map((v) => v.salePrice).toList()
          ..sort();

    _stockController.text = totalStock.toString();
    _mrpController.text = minPrice.toStringAsFixed(0);
    _sellingPriceController.text =
        sales.isNotEmpty ? sales.first.toStringAsFixed(0) : '';
  }

  Future<void> _submit() async {
    if (_isVariable && _variations.isNotEmpty) {
      _syncSummaryFromVariations();
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_images.isEmpty && _primaryImage.isEmpty) {
      Get.snackbar(
        'Image Required',
        'Please upload or add at least one product image.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.warningOrange,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    if (_isVariable && _variations.isEmpty) {
      Get.snackbar(
        'Variations Required',
        'Add at least one pack variation or switch to Single Product.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.warningOrange,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final mrp = double.parse(_mrpController.text.trim());
    final sellingRaw = _sellingPriceController.text.trim();
    final selling = sellingRaw.isEmpty ? mrp : double.parse(sellingRaw);
    final salePriceForApi = selling < mrp ? selling : 0.0;

    final primary =
        _primaryImage.isNotEmpty ? _primaryImage : _images.first;
    final orderedImages = [
      primary,
      ..._images.where((img) => img != primary),
    ];
    final brandName = _brandNameController.text.trim();
    final brandObj = brandName.isNotEmpty
        ? VendorBrandModel(
            id: widget.existingProduct?.brand?.id ?? '',
            name: brandName,
            image: _brandLogoController.text.trim(),
            isFeatured: widget.existingProduct?.brand?.isFeatured ?? false,
          )
        : null;

    final product = VendorProductModel(
      id: widget.existingProduct?.id ?? '',
      sku: _skuController.text.trim(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      mrp: mrp,
      salePrice: salePriceForApi,
      stock: int.parse(_stockController.text.trim()),
      thumbnail: primary,
      images: orderedImages,
      categoryId: _selectedCategoryId,
      subcategoryId: _selectedSubcategoryId,
      unit: _selectedUnit,
      lowStockThreshold: int.tryParse(_thresholdController.text.trim()) ?? 10,
      isActive: _isActive,
      isFeatured: _isFeatured,
      productType:
          _isVariable ? 'ProductType.variable' : 'ProductType.single',
      brand: brandObj,
      productAttributes: _isVariable ? _attributes : const [],
      productVariations: _isVariable ? _variations : const [],
    );

    final controller = Get.find<ProductController>();
    final saved = await controller.saveProduct(product);
    if (saved && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();
    final canFeature = Get.isRegistered<AuthController>()
        ? (Get.find<AuthController>()
                .currentVendor
                .value
                ?.vendorProfile
                ?.canFeatureProducts ??
            true)
        : true;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Product' : 'Add New Product'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Obx(
                    () => ProductImageManager(
                      images: _images,
                      primaryImage: _primaryImage,
                      isUploading: controller.isUploadingImages.value,
                      onPickGalleryImages: _pickAndUploadImages,
                      onAddImageUrl: (url) {
                        setState(() {
                          if (!_images.contains(url)) _images.add(url);
                          if (_primaryImage.isEmpty) _primaryImage = url;
                        });
                      },
                      onSetPrimary: (url) {
                        setState(() => _primaryImage = url);
                      },
                      onRemoveImage: (url) {
                        setState(() {
                          _images.remove(url);
                          if (_primaryImage == url) {
                            _primaryImage =
                                _images.isNotEmpty ? _images.first : '';
                          }
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Product Details', style: AppTextStyles.title),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        controller: _titleController,
                        label: 'Product Name',
                        hint: 'e.g. Organic Honeycrisp Apples',
                        prefixIcon: Iconsax.box,
                        validator: (v) =>
                            AppValidators.validateRequired('Product name', v),
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        controller: _skuController,
                        label: 'SKU / Product Code (Optional)',
                        hint: 'e.g. GR-FRT-001',
                        prefixIcon: Iconsax.barcode,
                      ),
                      const SizedBox(height: AppSizes.md),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Product Description',
                          hintText: 'Describe freshness, origin, and pack details',
                        ),
                      ),
                      const SizedBox(height: AppSizes.md),
                      Obx(() {
                        final topCategories = controller.topCategories;
                        final subCategories = _selectedCategoryId.isNotEmpty
                            ? controller.subcategoriesFor(_selectedCategoryId)
                            : const [];

                        final validCatValue = topCategories.any(
                          (c) => c.id == _selectedCategoryId,
                        )
                            ? _selectedCategoryId
                            : '';

                        return Column(
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: validCatValue,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                prefixIcon: Icon(Iconsax.category, size: 20),
                              ),
                              items: [
                                const DropdownMenuItem(
                                  value: '',
                                  child: Text('Select Category'),
                                ),
                                ...topCategories.map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name),
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedCategoryId = value ?? '';
                                  _selectedSubcategoryId = '';
                                });
                              },
                            ),
                            if (subCategories.isNotEmpty) ...[
                              const SizedBox(height: AppSizes.md),
                              DropdownButtonFormField<String>(
                                initialValue: subCategories.any(
                                  (s) => s.id == _selectedSubcategoryId,
                                )
                                    ? _selectedSubcategoryId
                                    : '',
                                decoration: const InputDecoration(
                                  labelText: 'Subcategory',
                                  prefixIcon: Icon(Iconsax.hierarchy_2, size: 20),
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: '',
                                    child: Text('None'),
                                  ),
                                  ...subCategories.map(
                                    (s) => DropdownMenuItem(
                                      value: s.id,
                                      child: Text(s.name),
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(
                                    () => _selectedSubcategoryId = value ?? '',
                                  );
                                },
                              ),
                            ],
                          ],
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Brand & Product Type',
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        controller: _brandNameController,
                        label: 'Brand Name (Cartify Showcase)',
                        hint: 'e.g. FarmToBucket Fresh',
                        prefixIcon: Iconsax.verify,
                      ),
                      const SizedBox(height: AppSizes.md),
                      AppTextField(
                        controller: _brandLogoController,
                        label: 'Brand Logo URL (Optional)',
                        hint: 'https://...',
                        prefixIcon: Iconsax.link,
                      ),
                      const SizedBox(height: AppSizes.md),
                      const Text(
                        'Product Type',
                        style: AppTextStyles.subtitle,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment<bool>(
                            value: false,
                            icon: Icon(Iconsax.box, size: 16),
                            label: Text('Single Product'),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            icon: Icon(Iconsax.hierarchy_2, size: 16),
                            label: Text('Variable (Packs)'),
                          ),
                        ],
                        selected: {_isVariable},
                        onSelectionChanged: (selection) {
                          setState(() => _isVariable = selection.first);
                        },
                      ),
                    ],
                  ),
                ),
                if (_isVariable) ...[
                  const SizedBox(height: AppSizes.md),
                  AppCard(
                    child: ProductVariationsSection(
                      attributes: _attributes,
                      variations: _variations,
                      availableImages: _images,
                      onAttributesChanged: (nextAttrs) =>
                          setState(() => _attributes = nextAttrs),
                      onVariationsChanged: (nextVars) {
                        setState(() {
                          _variations = nextVars;
                          _syncSummaryFromVariations();
                        });
                      },
                    ),
                  ),
                ],
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Pricing & Inventory',
                              style: AppTextStyles.title,
                            ),
                          ),
                          if (_calculatedDiscountPercent > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentGreenSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$_calculatedDiscountPercent% Discount',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.accentGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _mrpController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'MRP (₹)',
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: (v) {
                                final val = double.tryParse(v?.trim() ?? '');
                                if (val == null || val < 0) {
                                  return 'Invalid MRP';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _sellingPriceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Selling Price (₹)',
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: (v) {
                                final raw = v?.trim() ?? '';
                                if (raw.isEmpty) return null;
                                final selling = double.tryParse(raw);
                                final mrp = double.tryParse(
                                      _mrpController.text.trim(),
                                    ) ??
                                    0;
                                if (selling == null || selling < 0) {
                                  return 'Invalid price';
                                }
                                if (selling > mrp) {
                                  return 'Cannot exceed MRP';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _stockController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Stock Quantity',
                              ),
                              validator: (v) {
                                final stock = int.tryParse(v?.trim() ?? '');
                                if (stock == null || stock < 0) {
                                  return 'Invalid stock';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedUnit,
                              decoration: const InputDecoration(labelText: 'Unit'),
                              items: _units
                                  .map(
                                    (u) => DropdownMenuItem(
                                      value: u,
                                      child: Text(u),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedUnit = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      TextFormField(
                        controller: _thresholdController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Low Stock Alert Threshold',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                AppCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Product Active'),
                        subtitle: const Text(
                          'Visible to customers in your assigned city',
                          style: AppTextStyles.caption,
                        ),
                        value: _isActive,
                        activeThumbColor: AppColors.accentGreen,
                        onChanged: (val) => setState(() => _isActive = val),
                      ),
                      if (canFeature) ...[
                        const Divider(),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Featured Product'),
                          subtitle: const Text(
                            'Highlight in featured city placements',
                            style: AppTextStyles.caption,
                          ),
                          value: _isFeatured,
                          activeThumbColor: AppColors.primary,
                          onChanged: (val) => setState(() => _isFeatured = val),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                Obx(
                  () => AppButton(
                    label: _isEditing ? 'Save Changes' : 'Create Product',
                    isLoading: controller.isSaving.value,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
