import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:system_live/modules/auth/controller/otp_controller.dart';
import 'package:system_live/modules/auth/system_live_wordmark.dart';

class OtpScreen extends GetView<OtpController> {
  const OtpScreen({super.key});

  static const Color background = Color(0xFFFFFBFE);
  static const Color pink = Color(0xFFFF4FA3);
  static const Color purple = Color(0xFF9B6BFF);
  static const Color navy = Color(0xFF25213B);
  static const Color secondary = Color(0xFF858096);
  static const Color lightPink = Color(0xFFFFEFF6);
  static const Color lightPurple = Color(0xFFF3EDFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            _backButton(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [
                    const SizedBox(height: 15),

                    const SystemLiveWordmark(
                      fontSize: 32,
                      showUnderline: true,
                    ),

                    const SizedBox(height: 42),

                    _otpIllustration(),

                    const SizedBox(height: 32),

                    const Text(
                      'Verify your number',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: navy,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'We have sent a 6-digit verification code to',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Obx(
                          () => Text(
                        controller.phoneNumber.value.isEmpty
                            ? 'your mobile number'
                            : controller.phoneNumber.value,
                        style: const TextStyle(
                          color: purple,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    _otpBoxes(),

                    const SizedBox(height: 25),

                    _resendText(),

                    const SizedBox(height: 35),

                    _verifyButton(),

                    const SizedBox(height: 25),

                    _securityNote(),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _backButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 12, top: 5),
        child: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: navy,
            size: 21,
          ),
        ),
      ),
    );
  }

  Widget _otpIllustration() {
    return Container(
      height: 145,
      width: 145,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [lightPink, lightPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.12),
            blurRadius: 30,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 82,
            width: 82,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: pink.withOpacity(0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: purple,
              size: 49,
            ),
          ),
          const Positioned(
            top: 20,
            right: 23,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: pink,
              size: 23,
            ),
          ),
          const Positioned(
            bottom: 22,
            left: 22,
            child: Icon(
              Icons.lock_rounded,
              color: purple,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpBoxes() {
    return SizedBox(
      height: 68,
      child: Stack(
        children: [
          Obx(
                () => Row(
              children: List.generate(6, (index) {
                final value = controller.otp.value;
                final hasValue = index < value.length;

                return Expanded(
                  child: Container(
                    height: 58,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: hasValue ? pink : const Color(0xFFE4D9F5),
                        width: hasValue ? 1.7 : 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      hasValue ? value[index] : '',
                      style: const TextStyle(
                        color: navy,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          Positioned.fill(
            child: Opacity(
              opacity: 0.015,
              child: TextField(
                controller: controller.otpController,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 6,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
                onChanged: controller.onOtpChanged,
                onSubmitted: (_) => controller.verifyOtp(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resendText() {
    return Obx(() {
      final remaining = controller.secondsRemaining.value;

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Didn’t receive the code? ',
            style: TextStyle(
              color: secondary,
              fontSize: 13,
            ),
          ),
          if (remaining > 0)
            Text(
              '00:${remaining.toString().padLeft(2, '0')}',
              style: const TextStyle(
                color: purple,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            )
          else
            GestureDetector(
              onTap: controller.isResending.value
                  ? null
                  : controller.resendOtp,
              child: Text(
                controller.isResending.value
                    ? 'Sending...'
                    : 'Resend OTP',
                style: const TextStyle(
                  color: pink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _verifyButton() {
    return Obx(
          () => SizedBox(
        width: double.infinity,
        height: 60,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            gradient: const LinearGradient(
              colors: [pink, purple],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.22),
                blurRadius: 17,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: controller.isLoading.value
                  ? null
                  : controller.verifyOtp,
              child: Center(
                child: controller.isLoading.value
                    ? const SizedBox(
                  height: 23,
                  width: 23,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                    : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Verify & Continue',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _securityNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.shield_rounded,
          color: purple,
          size: 18,
        ),
        const SizedBox(width: 7),
        Text(
          'Your verification is secure',
          style: TextStyle(
            color: secondary.withOpacity(0.9),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}