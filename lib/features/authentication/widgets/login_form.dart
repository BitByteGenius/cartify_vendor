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
import 'package:vendor_cartify/core/widgets/app_text_field.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();

    return Form(
      key: controller.loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() {
            final notice = controller.sessionNotice.value;
            final error = controller.errorMessage.value;
            if (notice == null && error == null) {
              return const SizedBox.shrink();
            }
            final isNotice = error == null;
            return Container(
              margin: const EdgeInsets.only(bottom: AppSizes.md),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isNotice
                    ? AppColors.warningOrangeSoft
                    : AppColors.errorRedSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isNotice
                      ? AppColors.warningOrange.withValues(alpha: 0.4)
                      : AppColors.errorRed.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isNotice ? Iconsax.info_circle : Iconsax.warning_2,
                    size: 18,
                    color:
                        isNotice ? AppColors.warningOrange : AppColors.errorRed,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      error ?? notice!,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          AppTextField(
            controller: controller.identifierController,
            label: AppStrings.emailOrMobileLabel,
            hint: AppStrings.emailOrMobileHint,
            prefixIcon: Iconsax.sms,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: controller.allowDemoBypass
                ? (v) => AppValidators.validateRequired(
                      'Email or mobile number',
                      v,
                    )
                : AppValidators.validateEmailOrPhone,
          ),
          const SizedBox(height: AppSizes.md),
          Obx(
            () => AppTextField(
              controller: controller.passwordController,
              label: AppStrings.passwordLabel,
              prefixIcon: Iconsax.lock,
              obscureText: controller.hidePassword.value,
              textInputAction: TextInputAction.done,
              validator: (value) => controller.allowDemoBypass
                  ? AppValidators.validateRequired('Password', value)
                  : AppValidators.validatePassword(value),
              onFieldSubmitted: (_) => controller.signIn(),
              suffixIcon: IconButton(
                onPressed: controller.togglePasswordVisibility,
                icon: Icon(
                  controller.hidePassword.value
                      ? Iconsax.eye_slash
                      : Iconsax.eye,
                  size: 20,
                  color: AppColors.secondaryText,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            children: [
              Obx(
                () => Checkbox(
                  value: controller.rememberMe.value,
                  activeColor: AppColors.primary,
                  onChanged: controller.toggleRememberMe,
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.toggleRememberMe(
                    !controller.rememberMe.value,
                  ),
                  child: const Text(
                    AppStrings.rememberIdentifier,
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Get.toNamed(Routes.forgotPassword),
                child: Text(
                  AppStrings.forgotPassword,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Obx(
            () => AppButton(
              label: AppStrings.signIn,
              isLoading: controller.isSubmitting.value,
              onPressed: controller.signIn,
            ),
          ),
        ],
      ),
    );
  }
}
