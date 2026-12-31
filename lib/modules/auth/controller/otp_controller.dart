import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/services/api_services.dart';

class OtpController extends GetxController {
  static const previewEnabled = bool.fromEnvironment('OTP_UI_PREVIEW');

  final otpController = TextEditingController();

  final otp = ''.obs;
  final secondsRemaining = 30.obs;
  final isLoading = false.obs;
  final isResending = false.obs;

  final phoneNumber = ''.obs;

  Timer? _timer;
  bool isPreview = false;

  static const Color pink = Color(0xFFFF4FA3);
  static const Color purple = Color(0xFF9B6BFF);
  static const Color navy = Color(0xFF25213B);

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

    final arguments = Get.arguments;
    if (arguments is Map) {
      phoneNumber.value = arguments['phone']?.toString() ?? '';
      isPreview = previewEnabled && arguments['preview'] == true;
    }
    if (!isPreview) startTimer();
  }

  void onOtpChanged(String value) {
    otp.value = value;
  }

  void startTimer() {
    _timer?.cancel();

    secondsRemaining.value = 30;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value > 0) {
        secondsRemaining.value--;
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> resendOtp() async {
    if (isPreview || secondsRemaining.value > 0 || isResending.value) {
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
        'A new OTP request was created. Use 123456 for demo.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFF3EDFF),
        colorText: navy,
        borderRadius: 14,
        margin: const EdgeInsets.all(14),
        icon: const Icon(Icons.check_circle_rounded, color: purple),
      );
    } catch (error) {
      Get.snackbar(
        'Resend Failed',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFFEFF6),
        colorText: navy,
        borderRadius: 14,
        margin: const EdgeInsets.all(14),
        icon: const Icon(Icons.error_outline_rounded, color: pink),
      );
    } finally {
      isResending.value = false;
    }
  }

  Future<void> verifyOtp() async {
    if (isPreview) return;
    final enteredOtp = otp.value.trim();

    if (enteredOtp.length != 6 || !RegExp(r'^\d{6}$').hasMatch(enteredOtp)) {
      Get.snackbar(
        'Incomplete OTP',
        'Please enter all 6 digits.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFFEFF6),
        colorText: navy,
        borderRadius: 14,
        margin: const EdgeInsets.all(14),
        icon: const Icon(Icons.info_outline_rounded, color: pink),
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
          backgroundColor: const Color(0xFFF3EDFF),
          colorText: navy,
          borderRadius: 14,
          margin: const EdgeInsets.all(14),
          icon: const Icon(Icons.verified_rounded, color: purple),
        );

        Get.offAllNamed('/home');
      } else {
        Get.snackbar(
          'Verification Failed',
          result['message']?.toString() ??
              'Please check your OTP and try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFFEFF6),
          colorText: navy,
          borderRadius: 14,
          margin: const EdgeInsets.all(14),
          icon: const Icon(Icons.error_outline_rounded, color: pink),
        );
      }
    } catch (error) {
      Get.snackbar(
        'Verification Failed',
        error.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFFEFF6),
        colorText: navy,
        borderRadius: 14,
        margin: const EdgeInsets.all(14),
        icon: const Icon(Icons.error_outline_rounded, color: pink),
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
