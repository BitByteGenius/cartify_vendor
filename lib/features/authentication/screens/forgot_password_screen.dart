import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/utils/validators.dart';
import 'package:vendor_cartify/core/widgets/app_button.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/core/widgets/app_text_field.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';
import 'package:vendor_cartify/features/authentication/controllers/forgot_password_controller.dart';
import 'package:vendor_cartify/features/authentication/widgets/auth_header.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ForgotPasswordController(authRepository: Get.find<AuthRepository>()),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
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
                    title: AppStrings.forgotPasswordTitle,
                    subtitle: AppStrings.forgotPasswordSubtitle,
                    icon: Iconsax.key,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  AppCard(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    child: Obx(() {
                      if (controller.emailSent.value) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.accentGreenSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Iconsax.tick_circle,
                                    color: AppColors.accentGreen,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'If a vendor account exists for ${controller.emailController.text.trim()}, a reset link and token have been emailed.',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSizes.md),
                            AppButton(
                              label: 'Enter Reset Token',
                              onPressed: () =>
                                  Get.toNamed(Routes.resetPassword),
                            ),
                            const SizedBox(height: AppSizes.sm),
                            AppButton(
                              label: 'Back to Sign In',
                              isOutlined: true,
                              onPressed: () => Get.back(),
                            ),
                          ],
                        );
                      }

                      return Form(
                        key: controller.forgotFormKey,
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
                              controller: controller.emailController,
                              label: 'Registered Vendor Email',
                              hint: 'vendor@cartify.com',
                              prefixIcon: Iconsax.sms,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.done,
                              validator: AppValidators.validateEmail,
                              onFieldSubmitted: (_) =>
                                  controller.sendResetEmail(),
                            ),
                            const SizedBox(height: AppSizes.md),
                            AppButton(
                              label: AppStrings.sendResetLink,
                              isLoading: controller.isSubmitting.value,
                              onPressed: controller.sendResetEmail,
                            ),
                            const SizedBox(height: AppSizes.sm),
                            TextButton(
                              onPressed: () =>
                                  Get.toNamed(Routes.resetPassword),
                              child: const Text('Already have a reset token?'),
                            ),
                          ],
                        ),
                      );
                    }),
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
