import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/error_state_widget.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.darkNavy,
      body: SafeArea(
        child: Obx(() {
          final error = controller.sessionError.value;
          if (error != null && !controller.isCheckingSession.value) {
            return Container(
              color: AppColors.background,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ErrorStateWidget(
                    title: 'Unable to Verify Session',
                    message: error,
                    onRetry: controller.bootstrapSession,
                  ),
                  TextButton(
                    onPressed: controller.skipToSignIn,
                    child: const Text('Go to Sign In'),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Iconsax.shop,
                    color: AppColors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(height: AppSizes.md),
                Text(
                  AppStrings.appName,
                  style: AppTextStyles.headline.copyWith(color: AppColors.white),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  AppStrings.appTagline,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primaryLight,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
