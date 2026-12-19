import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:system_live/modules/auth/controller/otp_controller.dart';
import 'package:system_live/modules/auth/system_live_wordmark.dart';

class OtpScreen extends GetView<OtpController> {
  const OtpScreen({super.key});

  static const Color bg = Color(0xFF080510);
  static const Color pink = Color(0xFFFF00D4);
  static const Color purple = Color(0xFF9900FF);
  static const Color blue = Color(0xFF00C8FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -100,
            child: _glowCircle(
              300,
              purple.withOpacity(0.20),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: _glowCircle(
              300,
              blue.withOpacity(0.13),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _backButton(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 18),

                        const SystemLiveWordmark(
                          fontSize: 30,
                          showUnderline: true,
                        ),

                        const SizedBox(height: 45),

                        _heading(),

                        const SizedBox(height: 16),

                        _description(),

                        const SizedBox(height: 38),

                        _otpBoxes(),

                        const SizedBox(height: 25),

                        _resendText(),

                        const SizedBox(height: 35),

                        _verifyButton(),

                        const SizedBox(height: 25),

                        _securityIllustration(),

                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glowCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _backButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading() {
    return RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
        children: [
          TextSpan(text: 'Verify '),
          TextSpan(
            text: 'OTP',
            style: TextStyle(color: Color(0xFFB52BFF)),
          ),
        ],
      ),
    );
  }

  Widget _description() {
    return Obx(
          () => Column(
        children: [
          const Text(
            'Enter the 6-digit code sent to',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFBDB9CB),
              fontSize: 16,
              height: 1.6,
            ),
          ),
          Text(
            controller.phoneNumber.value.isEmpty
                ? 'your mobile number'
                : controller.phoneNumber.value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpBoxes() {
    return SizedBox(
      height: 66,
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
                    margin: const EdgeInsets.symmetric(
                      horizontal: 3,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF100C20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: hasValue ? pink : purple,
                        width: 1.3,
                      ),
                      boxShadow: hasValue
                          ? [
                        BoxShadow(
                          color: pink.withOpacity(0.15),
                          blurRadius: 12,
                        ),
                      ]
                          : [],
                    ),
                    child: Text(
                      hasValue ? value[index] : '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Transparent input field over the six boxes.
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
    return Obx(
          () {
        final remaining = controller.secondsRemaining.value;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Resend OTP in ',
              style: TextStyle(
                color: Color(0xFFBDB9CB),
                fontSize: 15,
              ),
            ),
            if (remaining > 0)
              Text(
                '00:${remaining.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: Color(0xFFD83BFF),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              GestureDetector(
                onTap: controller.resendOtp,
                child: const Text(
                  'Resend OTP',
                  style: TextStyle(
                    color: Color(0xFF00C8FF),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _verifyButton() {
    return Obx(
          () => GestureDetector(
        onTap: controller.isLoading.value
            ? null
            : controller.verifyOtp,
        child: Container(
          height: 62,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: const LinearGradient(
              colors: [pink, purple, blue],
            ),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.30),
                blurRadius: 20,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                controller.isLoading.value
                    ? 'Verifying...'
                    : 'Verify & Continue',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _securityIllustration() {
    return SizedBox(
      height: 210,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 145,
            width: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: purple.withOpacity(0.18),
                  blurRadius: 65,
                  spreadRadius: 12,
                ),
              ],
            ),
          ),
          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [pink, purple, blue],
              ).createShader(bounds);
            },
            child: const Icon(
              Icons.shield_rounded,
              color: Colors.white,
              size: 145,
            ),
          ),
          const Icon(
            Icons.lock_rounded,
            color: Colors.white,
            size: 55,
          ),
          Positioned(
            top: 15,
            right: 65,
            child: Icon(
              Icons.auto_awesome,
              color: pink.withOpacity(0.8),
              size: 20,
            ),
          ),
          Positioned(
            bottom: 20,
            left: 65,
            child: Icon(
              Icons.auto_awesome,
              color: blue.withOpacity(0.8),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}