import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/services/api_services.dart';

class LoginController extends GetxController {
  final TextEditingController phoneController = TextEditingController();

  final RxBool isLoading = false.obs;

  static const Color pink = Color(0xFFFF4FA3);
  static const Color purple = Color(0xFF9B6BFF);
  static const Color navy = Color(0xFF25213B);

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

      final result = await ApiService.sendOtp(phone: phone);

      if (result['success'] == true) {
        Get.toNamed(
          '/otp',
          arguments: {
            'phone': '+91$phone',
          },
        );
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
        error.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void showError(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: const Color(0xFFFFEFF6),
      colorText: navy,
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: 14,
      margin: const EdgeInsets.all(14),
      icon: const Icon(
        Icons.error_outline_rounded,
        color: pink,
      ),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }
}