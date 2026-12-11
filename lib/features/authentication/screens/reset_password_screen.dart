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
import 'package:vendor_cartify/data/repositories/auth_repository.dart';
import 'package:vendor_cartify/features/authentication/controllers/forgot_password_controller.dart';
import 'package:vendor_cartify/features/authentication/widgets/auth_header.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ForgotPasswordController>()
        ? Get.find<ForgotPasswordController>()
        : Get.put(
            ForgotPasswordController(
              authRepository: Get.find<AuthRepository>(),
            ),
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(
                    title: AppStrings.resetPasswordTitle,
                    subtitle: AppStrings.resetPasswordSubtitle,
                    icon: Iconsax.lock_1,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  AppCard(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    child: Obx(
                      () => Form(
                        key: controller.resetFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (controller.errorMessage.value != null)
                              Container(
                                margin:
                                    const EdgeInsets.only(bottom: AppSizes.md),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.errorRedSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  controller.errorMessage.value!,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.errorRed,
                                  ),
                                ),
                              ),
                            AppTextField(
                              controller: controller.tokenController,
                              label: 'Reset Token',
                              prefixIcon: Iconsax.ticket,
                              textInputAction: TextInputAction.next,
                              validator: (v) =>
                                  AppValidators.validateRequired('Reset token', v),
                            ),
                            const SizedBox(height: AppSizes.md),
                            AppTextField(
                              controller: controller.newPasswordController,
                              label: 'New Password',
                              prefixIcon: Iconsax.lock,
                              obscureText: controller.hideNewPassword.value,
                              textInputAction: TextInputAction.next,
                              validator: AppValidators.validatePassword,
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    controller.hideNewPassword.toggle(),
                                icon: Icon(
                                  controller.hideNewPassword.value
                                      ? Iconsax.eye_slash
                                      : Iconsax.eye,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.md),
                            AppTextField(
                              controller: controller.confirmPasswordController,
                              label: 'Confirm New Password',
                              prefixIcon: Iconsax.lock_1,
                              obscureText: controller.hideConfirmPassword.value,
                              textInputAction: TextInputAction.done,
                              validator: (v) =>
                                  AppValidators.validateConfirmPassword(
                                v,
                                controller.newPasswordController.text,
                              ),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    controller.hideConfirmPassword.toggle(),
                                icon: Icon(
                                  controller.hideConfirmPassword.value
                                      ? Iconsax.eye_slash
                                      : Iconsax.eye,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.md),
                            AppButton(
                              label: AppStrings.resetPasswordButton,
                              isLoading: controller.isSubmitting.value,
                              onPressed: controller.submitNewPassword,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
