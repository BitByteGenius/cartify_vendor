import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/validators.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/app_text_field.dart';
import 'package:vendor_cartify/features/profile/controllers/profile_controller.dart';
import 'package:vendor_cartify/features/profile/repositories/profile_repository.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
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
    final success = await controller.changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );
    if (success && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _resolveController();

    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Update Account Password',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Choose a strong password with at least 6 characters to keep your vendor account secure.',
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _currentPasswordController,
                      label: 'Current Password',
                      prefixIcon: Iconsax.lock,
                      obscureText: _obscureCurrent,
                      textInputAction: TextInputAction.next,
                      validator: (v) => AppValidators.validatePassword(v),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureCurrent ? Iconsax.eye_slash : Iconsax.eye,
                          size: 18,
                          color: AppColors.secondaryText,
                        ),
                        onPressed: () =>
                            setState(() => _obscureCurrent = !_obscureCurrent),
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _newPasswordController,
                      label: 'New Password',
                      prefixIcon: Iconsax.key,
                      obscureText: _obscureNew,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final base = AppValidators.validatePassword(v);
                        if (base != null) return base;
                        if (v == _currentPasswordController.text) {
                          return 'New password must differ from current password';
                        }
                        return null;
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureNew ? Iconsax.eye_slash : Iconsax.eye,
                          size: 18,
                          color: AppColors.secondaryText,
                        ),
                        onPressed: () =>
                            setState(() => _obscureNew = !_obscureNew),
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    AppTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirm New Password',
                      prefixIcon: Iconsax.key,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      validator: (v) => AppValidators.validateConfirmPassword(
                        v,
                        _newPasswordController.text,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm ? Iconsax.eye_slash : Iconsax.eye,
                          size: 18,
                          color: AppColors.secondaryText,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              Obx(
                () => AppButton(
                  label: 'Update Password',
                  icon: Iconsax.shield_tick,
                  isLoading: controller.isChangingPassword.value,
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
