import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/services/api_services.dart';
import 'package:system_live/services/profile_api-service.dart';

class OtpController extends GetxController {
  static const bool previewEnabled = true;

  final TextEditingController otpController =
  TextEditingController();

  final otp = ''.obs;
  final secondsRemaining = 30.obs;
  final isLoading = false.obs;
  final isResending = false.obs;

  final phoneNumber = ''.obs;

  bool isPreview = false;
  bool isOfflineMode = false;

  Timer? _timer;

  String get cleanPhoneNumber {
    final value =
    phoneNumber.value.replaceAll(RegExp(r'\D'), '');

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
      phoneNumber.value =
          arguments['phone']?.toString() ?? '';

      isPreview = arguments['preview'] == true;

      isOfflineMode =
          arguments['offlineMode'] == true;
    }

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

  // RESEND OTP

  Future<void> resendOtp() async {
    if (secondsRemaining.value > 0 ||
        isResending.value) {
      return;
    }

    if (isPreview) {
      otpController.clear();
      otp.value = '';
      startTimer();

      Get.snackbar(
        'Preview Mode',
        'Use demo OTP 123456.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );

      return;
    }

    try {
      isResending.value = true;

      final result = await ApiService.sendOtp(
        phone: cleanPhoneNumber,
      );

      isOfflineMode =
          result['offlineMode'] == true;

      otpController.clear();
      otp.value = '';

      startTimer();

      Get.snackbar(
        isOfflineMode
            ? 'Offline Demo OTP'
            : 'OTP Requested',
        isOfflineMode
            ? 'Use demo OTP 123456.'
            : 'OTP request sent successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );
    } catch (error) {
      Get.snackbar(
        'Resend Failed',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );
    } finally {
      isResending.value = false;
    }
  }

  // NAVIGATE AFTER PROFILE CHECK

  Future<void> _continueAfterVerification({
    required bool offline,
  }) async {
    if (offline) {
      Get.offAllNamed(AppRoutes.home);
      return;
    }

    try {
      final profile =
      await ProfileApiService.instance.getMyProfile();

      if (profile['profile_completed'] == true) {
        Get.offAllNamed(AppRoutes.home);
        return;
      }

      final profileCreated = await Get.toNamed<bool>(
        AppRoutes.profileCreation,
      );

      if (profileCreated == true) {
        Get.offAllNamed(AppRoutes.home);
      }
    } catch (error) {
      Get.snackbar(
        'Profile Loading Failed',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }

  // VERIFY OTP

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

    FocusManager.instance.primaryFocus?.unfocus();

    // PREVIEW MODE

    if (isPreview) {
      if (enteredOtp != ApiService.offlineDemoOtp) {
        Get.snackbar(
          'Invalid Demo OTP',
          'For preview, enter 123456.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF24152F),
          colorText: Colors.white,
        );

        return;
      }

      Get.offAllNamed(AppRoutes.home);
      return;
    }

    try {
      isLoading.value = true;

      final result = await ApiService.verifyOtp(
        phone: cleanPhoneNumber,
        otp: enteredOtp,
      );

      if (result['success'] != true) {
        throw Exception('OTP verification failed');
      }

      isOfflineMode =
          result['offlineMode'] == true;

      Get.snackbar(
        isOfflineMode
            ? 'Demo Verification Successful'
            : 'Verified Successfully',
        isOfflineMode
            ? 'SYSTEM LIVE offline demo mode activated.'
            : 'Your phone number has been verified.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF24152F),
        colorText: Colors.white,
      );

      await _continueAfterVerification(
        offline: isOfflineMode,
      );
    } catch (error) {
      Get.snackbar(
        'Verification Failed',
        error.toString().replaceFirst('Exception: ', ''),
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