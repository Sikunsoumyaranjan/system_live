import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/services/api_services.dart';

class OtpController extends GetxController {
  final otpController = TextEditingController();

  final otp = ''.obs;
  final secondsRemaining = 30.obs;
  final isLoading = false.obs;
  final isResending = false.obs;

  final phoneNumber = ''.obs;

  Timer? _timer;

  String get cleanPhoneNumber {
    // Backend expects 10 digits, not +91XXXXXXXXXX.
    final value = phoneNumber.value.replaceAll(RegExp(r'\D'), '');

    if (value.length == 12 && value.startsWith('91')) {
      return value.substring(2);
    }

    return value;
  }

  @override
  void onInit() {
    super.onInit();

    phoneNumber.value =
        Get.arguments?['phone']?.toString() ?? '';

    startTimer();
  }

  void onOtpChanged(String value) {
    otp.value = value;
  }

  void startTimer() {
    _timer?.cancel();
    secondsRemaining.value = 30;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (secondsRemaining.value > 0) {
          secondsRemaining.value--;
        } else {
          timer.cancel();
        }
      },
    );
  }

  Future<void> resendOtp() async {
    if (secondsRemaining.value > 0 || isResending.value) {
      return;
    }

    try {
      isResending.value = true;

      await ApiService.sendOtp(phone: cleanPhoneNumber);

      otpController.clear();
      otp.value = '';

      startTimer();

      Get.snackbar(
        'OTP Requested',
        'A new demo OTP request was created. Use 123456.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );
    } catch (error) {
      Get.snackbar(
        'Resend Failed',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );
    } finally {
      isResending.value = false;
    }
  }

  Future<void> verifyOtp() async {
    final enteredOtp = otp.value.trim();

    if (enteredOtp.length != 6 ||
        !RegExp(r'^\d{6}$').hasMatch(enteredOtp)) {
      Get.snackbar(
        'Incomplete OTP',
        'Please enter all 6 digits.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );
      return;
    }

    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final result = await ApiService.verifyOtp(
        phone: cleanPhoneNumber,
        otp: enteredOtp,
      );

      if (result['success'] == true) {
        Get.snackbar(
          'Verified Successfully',
          'Your phone number has been verified.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF24152F),
          colorText: Colors.white,
        );

        Get.offAllNamed('/home');
      }
    } catch (error) {
      Get.snackbar(
        'Verification Failed',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    otpController.dispose();
    super.onClose();
  }
}