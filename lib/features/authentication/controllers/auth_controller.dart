import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  AuthController({
    required AuthRepository authRepository,
    this.autoBootstrap = true,
  }) : this._authRepository = authRepository;

  final AuthRepository _authRepository;
  final bool autoBootstrap;

  final Rx<VendorUserModel?> currentVendor = Rx<VendorUserModel?>(null);
  final RxBool isCheckingSession = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool hidePassword = true.obs;
  final RxBool rememberMe = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString sessionError = RxnString();
  final RxnString sessionNotice = RxnString();

  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();

  bool get isAuthenticated => currentVendor.value != null;

  @override
  void onInit() {
    super.onInit();
    _loadRememberedIdentifier();
    if (autoBootstrap) {
      bootstrapSession();
    }
  }

  @override
  void onClose() {
    identifierController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> _loadRememberedIdentifier() async {
    final saved = await _authRepository.getRememberedIdentifier();
    if (saved != null && saved.isNotEmpty) {
      identifierController.text = saved;
      rememberMe.value = true;
    }
  }

  Future<void> bootstrapSession() async {
    isCheckingSession.value = true;
    sessionError.value = null;

    try {
      final vendor = await _authRepository.restoreSession();
      currentVendor.value = vendor;
      isCheckingSession.value = false;

      if (vendor != null) {
        Get.offAllNamed(Routes.home);
      } else {
        Get.offAllNamed(Routes.login);
      }
    } catch (e) {
      isCheckingSession.value = false;
      sessionError.value = e.toString();
    }
  }

  Future<bool> signIn() async {
    errorMessage.value = null;
    sessionNotice.value = null;

    if (!(loginFormKey.currentState?.validate() ?? false)) {
      return false;
    }

    isSubmitting.value = true;
    try {
      final identifier = identifierController.text.trim();
      final password = passwordController.text;

      final vendor = await _authRepository.login(
        identifier: identifier,
        password: password,
      );

      if (rememberMe.value) {
        await _authRepository.saveRememberedIdentifier(identifier);
      } else {
        await _authRepository.clearRememberedIdentifier();
      }

      passwordController.clear();
      currentVendor.value = vendor;
      Get.offAllNamed(Routes.home);
      return true;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> logout() async {
    isSubmitting.value = true;
    try {
      await _authRepository.logout();
      currentVendor.value = null;
      sessionNotice.value = null;
      errorMessage.value = null;
      Get.offAllNamed(Routes.login);
    } finally {
      isSubmitting.value = false;
    }
  }

  void handleSessionExpired() {
    currentVendor.value = null;
    sessionNotice.value = AppStrings.sessionExpiredMessage;
    if (Get.currentRoute != Routes.login) {
      Get.offAllNamed(Routes.login);
    }
  }

  void togglePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }
}
