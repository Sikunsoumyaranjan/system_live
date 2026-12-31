import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/services/api_services.dart';

class LoginController extends GetxController {
  static const bool previewEnabled = true;

  final TextEditingController phoneController =
  TextEditingController();

  final RxBool isLoading = false.obs;

  bool isValidIndianMobile(String phone) {
    return RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone);
  }

  // ==========================================
  // SEND OTP
  // ==========================================

  Future<void> sendOtp() async {
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      showError(
        'Mobile Number Required',
        'Please enter your mobile number.',
      );
      return;
    }

    if (!isValidIndianMobile(phone)) {
      showError(
        'Invalid Mobile Number',
        'Enter a valid 10-digit Indian mobile number.',
      );
      return;
    }

    if (isLoading.value) return;

    FocusManager.instance.primaryFocus?.unfocus();

    try {
      isLoading.value = true;

      final result = await ApiService.sendOtp(
        phone: phone,
      );

      if (result['success'] == true) {
        final offlineMode =
            result['offlineMode'] == true;

        Get.toNamed(
          '/otp',
          arguments: {
            'phone': '+91$phone',
            'preview': false,
            'offlineMode': offlineMode,
          },
        );

        if (offlineMode) {
          showInfo(
            'Offline Demo Mode',
            'Server unavailable. Use demo OTP 123456.',
          );
        }
      } else {
        showError(
          'OTP Request Failed',
          result['message']?.toString() ??
              'Unable to send OTP. Please try again.',
        );
      }
    } catch (error) {
      showError(
        'OTP Request Failed',
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ==========================================
  // OPEN PREVIEW OTP
  // ==========================================

  void openPreviewOtp() {
    Get.toNamed(
      '/otp',
      arguments: {
        'phone': '+91 9999999999',
        'preview': true,
        'offlineMode': true,
      },
    );
  }

  // ==========================================
  // INFORMATION MESSAGE
  // ==========================================

  void showInfo(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: const Color(0xFF24152F),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }

  // ==========================================
  // ERROR MESSAGE
  // ==========================================

  void showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: const Color(0xFF24152F),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}