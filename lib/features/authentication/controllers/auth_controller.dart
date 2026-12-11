import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/constants/api_constants.dart';
import 'package:vendor_cartify/core/constants/app_strings.dart';
import 'package:vendor_cartify/core/routes/routes.dart';
import 'package:vendor_cartify/data/models/city_model.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  AuthController({
    required this._authRepository,
    this.autoBootstrap = true,
    this.allowDemoBypass = ApiConstants.devBypassLogin,
  });

  final AuthRepository _authRepository;
  final bool autoBootstrap;
  final bool allowDemoBypass;

  final Rx<VendorUserModel?> currentVendor = Rx<VendorUserModel?>(null);
  final RxBool isCheckingSession = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isBypassSession = false.obs;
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

      isBypassSession.value = false;
      passwordController.clear();
      currentVendor.value = vendor;
      Get.offAllNamed(Routes.home);
      return true;
    } catch (e) {
      if (allowDemoBypass) {
        final identifier = identifierController.text.trim();
        if (rememberMe.value) {
          await _authRepository.saveRememberedIdentifier(identifier);
        } else {
          await _authRepository.clearRememberedIdentifier();
        }
        isBypassSession.value = true;
        passwordController.clear();
        currentVendor.value = _buildBypassVendor(identifier);
        Get.offAllNamed(Routes.home);
        return true;
      }
      errorMessage.value = e.toString();
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  VendorUserModel _buildBypassVendor(String identifier) {
    final isEmail = identifier.contains('@');
    return VendorUserModel(
      id: 'dev-bypass-vendor',
      firstName: 'Demo',
      lastName: 'Vendor',
      username: 'dev_vendor',
      email: isEmail ? identifier : 'vendor@cartify.com',
      phoneNumber: isEmail ? '9876543210' : identifier,
      role: 'vendor',
      isActive: true,
      isEmailVerified: true,
      assignedCity: const CityModel(
        id: 'dev-city-mumbai',
        name: 'Mumbai',
        state: 'Maharashtra',
        country: 'India',
        code: 'MUM',
      ),
      vendorProfile: const VendorProfileModel(
        businessName: 'FarmToBucket Mumbai Hub',
        businessAddress: 'Plot 14, APMC Market, Vashi',
        accountStatus: 'active',
        commissionRate: 10,
      ),
    );
  }

  Future<void> logout() async {
    isSubmitting.value = true;
    try {
      await _authRepository.logout();
      isBypassSession.value = false;
      currentVendor.value = null;
      sessionNotice.value = null;
      errorMessage.value = null;
      Get.offAllNamed(Routes.login);
    } finally {
      isSubmitting.value = false;
    }
  }

  void handleSessionExpired() {
    if (isBypassSession.value) return;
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
