import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/validators.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/app_text_field.dart';
import 'package:vendor_cartify/core/widgets/city_badge.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/profile/controllers/profile_controller.dart';
import 'package:vendor_cartify/features/profile/repositories/profile_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, this.vendor});

  final VendorUserModel? vendor;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _businessNameController;
  late final TextEditingController _businessAddressController;

  late final VendorUserModel _initialVendor;

  @override
  void initState() {
    super.initState();
    final current = widget.vendor ??
        (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>().currentVendor.value
            : null);
    _initialVendor = current ??
        const VendorUserModel(
          id: '',
          firstName: '',
          lastName: '',
          username: '',
          email: '',
          phoneNumber: '',
          role: 'vendor',
        );

    _firstNameController =
        TextEditingController(text: _initialVendor.firstName);
    _lastNameController = TextEditingController(text: _initialVendor.lastName);
    _phoneController =
        TextEditingController(text: _initialVendor.phoneNumber);
    _businessNameController = TextEditingController(
      text: _initialVendor.vendorProfile?.businessName ?? '',
    );
    _businessAddressController = TextEditingController(
      text: _initialVendor.vendorProfile?.businessAddress ?? '',
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _businessAddressController.dispose();
    super.dispose();
  }

  ProfileController _resolveController() {
    if (Get.isRegistered<ProfileController>()) {
      return Get.find<ProfileController>();
    }
    return Get.put(
      ProfileController(repository: Get.find<ProfileRepository>()),
    );
  }

  Future<void> _submit(ProfileController controller) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final success = await controller.updateVendorDetails(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phoneNumber: _phoneController.text,
      businessName: _businessNameController.text,
      businessAddress: _businessAddressController.text,
    );
    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _resolveController();
    final city = _initialVendor.assignedCity;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Vendor Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                backgroundColor: AppColors.surfaceSubtle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Admin-Managed Identity',
                            style: AppTextStyles.subtitle,
                          ),
                        ),
                        if (city != null)
                          CityBadge(
                            cityName: city.name,
                            stateName: city.state,
                            compact: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Email: ${_initialVendor.email}',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      AppStrings.cityLockedTooltip,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Personal & Contact Details',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _firstNameController,
                      label: 'First Name',
                      prefixIcon: Iconsax.user,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          AppValidators.validateRequired('First name', v),
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _lastNameController,
                      label: 'Last Name',
                      prefixIcon: Iconsax.user,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          AppValidators.validateRequired('Last name', v),
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _phoneController,
                      label: 'Registered Mobile Number',
                      prefixIcon: Iconsax.call,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final requiredError = AppValidators.validateRequired(
                          'Mobile number',
                          v,
                        );
                        if (requiredError != null) return requiredError;
                        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.length < 10 || digits.length > 15) {
                          return 'Enter a valid mobile number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Business Information',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _businessNameController,
                      label: 'Business Name',
                      prefixIcon: Iconsax.shop,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          AppValidators.validateRequired('Business name', v),
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _businessAddressController,
                      label: 'Business Address',
                      prefixIcon: Iconsax.location,
                      textInputAction: TextInputAction.done,
                      validator: (v) =>
                          AppValidators.validateRequired('Business address', v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              Obx(
                () => AppButton(
                  label: 'Save Changes',
                  icon: Iconsax.tick_circle,
                  isLoading: controller.isSaving.value,
                  onPressed: () => _submit(controller),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
