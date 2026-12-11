import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vendor_cartify/core/theme/app_colors.dart';
import 'package:vendor_cartify/data/models/vendor_user_model.dart';
import 'package:vendor_cartify/features/authentication/controllers/auth_controller.dart';
import 'package:vendor_cartify/features/profile/repositories/profile_repository.dart';

class ProfileController extends GetxController {
  ProfileController({required this._repository});

  final ProfileRepository _repository;

  final RxBool isSaving = false.obs;
  final RxBool isUploadingLogo = false.obs;
  final RxBool isChangingPassword = false.obs;

  Future<bool> updateVendorDetails({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String businessName,
    required String businessAddress,
  }) async {
    isSaving.value = true;
    try {
      final updated = await _repository.updateProfile(
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        phoneNumber: phoneNumber.trim(),
        businessName: businessName.trim(),
        businessAddress: businessAddress.trim(),
      );
      if (Get.isRegistered<AuthController>()) {
        Get.find<AuthController>().currentVendor.value = updated;
      }
      _showFeedback('Profile Saved', 'Vendor profile updated successfully.', false);
      return true;
    } catch (e) {
      _showFeedback('Update Failed', e.toString(), true);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateNotificationPreferences(
    NotificationPreferencesModel prefs,
  ) async {
    isSaving.value = true;
    try {
      final updated = await _repository.updateProfile(
        notificationPreferences: prefs,
      );
      if (Get.isRegistered<AuthController>()) {
        Get.find<AuthController>().currentVendor.value = updated;
      }
      _showFeedback('Preferences Saved', 'Notification preferences updated.', false);
      return true;
    } catch (e) {
      _showFeedback('Save Failed', e.toString(), true);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> uploadBusinessLogo(String filePath) async {
    isUploadingLogo.value = true;
    try {
      final updated = await _repository.uploadLogo(filePath);
      if (Get.isRegistered<AuthController>()) {
        Get.find<AuthController>().currentVendor.value = updated;
      }
      _showFeedback('Logo Updated', 'Business logo uploaded successfully.', false);
      return true;
    } catch (e) {
      _showFeedback('Upload Failed', e.toString(), true);
      return false;
    } finally {
      isUploadingLogo.value = false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    isChangingPassword.value = true;
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _showFeedback('Password Updated', 'Your password has been changed.', false);
      return true;
    } catch (e) {
      _showFeedback('Change Failed', e.toString(), true);
      return false;
    } finally {
      isChangingPassword.value = false;
    }
  }

  void _showFeedback(String title, String message, bool isError) {
    if (Get.testMode) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? AppColors.errorRed : AppColors.accentGreen,
      colorText: AppColors.white,
      margin: const EdgeInsets.all(16),
    );
  }
}
