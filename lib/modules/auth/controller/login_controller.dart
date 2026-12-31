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
        Get.toNamed(
          '/otp',
          arguments: {
            'phone': '+91$phone',
            'preview': false,
            'offlineMode': result['offlineMode'] == true,
          },
        );

        if (result['offlineMode'] == true) {
          showInfo(
            'Offline Demo Mode',
            'Server unavailable. Use demo OTP 123456.',
          );
        }
      }
    } catch (error) {
      showError(
        'OTP Request Failed',
        error.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }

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