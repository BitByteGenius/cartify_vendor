import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/constants/app_sizes.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/core/theme/app_text_styles.dart';
import 'package:vendor_cartify/core/widgets/app_card.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/authentication/widgets/auth_header.dart';
import 'package:vendor_cartify/features/authentication/widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Future<void> _showServerConfigDialog(
    BuildContext context,
    AuthController controller,
  ) async {
    final urlController = TextEditingController(
      text: controller.activeServerUrl.value,
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter the Cartify backend API URL (e.g. http://localhost:5000/api/ with USB adb reverse, or your PC LAN IP over Wi-Fi).',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSizes.sm),
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'API Base URL',
                hintText: 'http://localhost:5000/api/',
              ),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await controller.resetServerBaseUrl();
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Reset Default'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await controller.updateServerBaseUrl(urlController.text);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    urlController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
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
                    title: AppStrings.signInTitle,
                    subtitle: AppStrings.signInSubtitle,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  const AppCard(
                    padding: EdgeInsets.all(AppSizes.lg),
                    child: LoginForm(),
                  ),
                  const SizedBox(height: AppSizes.md),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Iconsax.shield_tick,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Single-vendor city access: Each vendor account is locked to one city assigned by the Super Admin.',
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!ApiConstants.hasCustomBaseUrl) ...[
                    const SizedBox(height: AppSizes.sm),
                    Obx(
                      () => TextButton.icon(
                        onPressed: () =>
                            _showServerConfigDialog(context, authController),
                        icon: const Icon(Iconsax.setting_2, size: 16),
                        label: Text(
                          'Server: ${authController.activeServerUrl.value}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
