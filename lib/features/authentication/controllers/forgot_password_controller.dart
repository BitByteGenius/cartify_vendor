import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';

class ForgotPasswordController extends GetxController {
  ForgotPasswordController({required AuthRepository authRepository})
      : this._authRepository = authRepository;

  final AuthRepository _authRepository;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController tokenController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final GlobalKey<FormState> forgotFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> resetFormKey = GlobalKey<FormState>();

  final RxBool isSubmitting = false.obs;
  final RxBool emailSent = false.obs;
  final RxBool hideNewPassword = true.obs;
  final RxBool hideConfirmPassword = true.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onClose() {
    emailController.dispose();
    tokenController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  Future<bool> sendResetEmail() async {
    errorMessage.value = null;
    if (!(forgotFormKey.currentState?.validate() ?? false)) {
      return false;
    }

    isSubmitting.value = true;
    try {
      await _authRepository.forgotPassword(emailController.text.trim());
      emailSent.value = true;
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> submitNewPassword() async {
    errorMessage.value = null;
    if (!(resetFormKey.currentState?.validate() ?? false)) {
      return false;
    }

    isSubmitting.value = true;
    try {
      await _authRepository.resetPassword(
        token: tokenController.text.trim(),
        password: newPasswordController.text,
      );
      Get.snackbar(
        'Password Updated',
        'Your password has been reset. Please sign in with your new password.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.accentGreen,
        colorText: AppColors.white,
        margin: const EdgeInsets.all(16),
      );
      Get.offAllNamed(Routes.login);
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
