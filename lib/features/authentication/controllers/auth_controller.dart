import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/network/dio_client.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  AuthController({
    required this._authRepository,
    this.autoBootstrap = true,
  });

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
  final RxString activeServerUrl = ApiConstants.baseUrl.obs;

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

  void _navigateOffAll(String routeName) {
    if (Get.key.currentState != null) {
      Get.offAllNamed(routeName);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.offAllNamed(routeName);
    });
  }

  Future<void> bootstrapSession() async {
    isCheckingSession.value = true;
    sessionError.value = null;

    try {
      final vendor = await _authRepository.restoreSession();
      currentVendor.value = vendor;
      isCheckingSession.value = false;

      if (vendor != null) {
        _navigateOffAll(Routes.home);
      } else {
        _navigateOffAll(Routes.login);
      }
    } catch (e) {
      isCheckingSession.value = false;
      sessionError.value = e.toString();
    }
  }

  Future<void> skipToSignIn() async {
    await _authRepository.clearStoredSession();
    currentVendor.value = null;
    sessionError.value = null;
    isCheckingSession.value = false;
    _navigateOffAll(Routes.login);
  }

  Future<void> updateServerBaseUrl(String rawUrl) async {
    final normalized = await _authRepository.saveCustomBaseUrl(rawUrl);
    if (Get.isRegistered<DioClient>()) {
      Get.find<DioClient>().updateBaseUrl(normalized);
    } else {
      ApiConstants.setRuntimeBaseUrl(normalized);
    }
    activeServerUrl.value = ApiConstants.baseUrl;
    errorMessage.value = null;
  }

  Future<void> resetServerBaseUrl() async {
    await _authRepository.clearCustomBaseUrl();
    if (Get.isRegistered<DioClient>()) {
      Get.find<DioClient>().updateBaseUrl(null);
    } else {
      ApiConstants.setRuntimeBaseUrl(null);
    }
    activeServerUrl.value = ApiConstants.baseUrl;
    errorMessage.value = null;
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

      activeServerUrl.value = ApiConstants.baseUrl;
      passwordController.clear();
      currentVendor.value = vendor;
      _navigateOffAll(Routes.home);
      return true;
    } catch (e) {
      activeServerUrl.value = ApiConstants.baseUrl;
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
      _navigateOffAll(Routes.login);
    } finally {
      isSubmitting.value = false;
    }
  }

  void handleSessionExpired() {
    currentVendor.value = null;
    sessionNotice.value = AppStrings.sessionExpiredMessage;
    if (Get.currentRoute != Routes.login) {
      _navigateOffAll(Routes.login);
    }
  }

  void togglePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  void toggleRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }
}
