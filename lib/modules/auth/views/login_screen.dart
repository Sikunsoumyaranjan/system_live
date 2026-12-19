import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:system_live/modules/auth/controller/login_controller.dart';
import 'package:system_live/modules/auth/system_live_wordmark.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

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
          // Background glow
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
                        const SizedBox(height: 20),

                        // SYSTEM LIVE branding
                        const SystemLiveWordmark(
                          fontSize: 38,
                          showUnderline: true,
                        ),

                        const SizedBox(height: 48),

                        // Heading
                        _heading(),

                        const SizedBox(height: 15),

                        // Description
                        _description(),

                        const SizedBox(height: 38),

                        // Mobile input
                        _phoneInput(),

                        const SizedBox(height: 28),

                        // Send OTP button
                        _sendOtpButton(),

                        const SizedBox(height: 25),

                        // Security illustration
                        _securityIllustration(),

                        const SizedBox(height: 25),

                        // Footer
                        _footer(),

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

  // BACKGROUND GLOW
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

  // BACK BUTTON
  Widget _backButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 10,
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

  // HEADING
  Widget _heading() {
    return Column(
      children: [
        const Text(
          'Enter Your',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 3),

        ShaderMask(
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [pink, purple, blue],
            ).createShader(bounds);
          },
          child: const Text(
            'Mobile Number',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  // DESCRIPTION
  Widget _description() {
    return const Text(
      "We'll send a verification code to\nyour mobile number.",
      textAlign: TextAlign.center,
      style: TextStyle(
        color: Color(0xFFBDB9CB),
        fontSize: 16,
        height: 1.6,
      ),
    );
  }

  // PHONE INPUT
  Widget _phoneInput() {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF100C20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: purple.withOpacity(0.8),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.10),
            blurRadius: 15,
          ),
        ],
      ),
      child: Row(
        children: [
          const Text(
            '🇮🇳',
            style: TextStyle(fontSize: 24),
          ),

          const SizedBox(width: 8),

          const Text(
            '+91',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(width: 7),

          const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white60,
          ),

          Container(
            height: 30,
            width: 1,
            color: Colors.white24,
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
          ),

          Expanded(
            child: TextField(
              controller: controller.phoneController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
              decoration: const InputDecoration(
                hintText: 'Enter Your Number',
                hintStyle: TextStyle(
                  color: Colors.white38,
                  fontSize: 17,
                ),
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (_) => controller.sendOtp(),
            ),
          ),
        ],
      ),
    );
  }

  // SEND OTP BUTTON
  Widget _sendOtpButton() {
    return Obx(
          () => GestureDetector(
        onTap: controller.isLoading.value
            ? null
            : controller.sendOtp,
        child: Container(
          height: 64,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: const LinearGradient(
              colors: [pink, purple, blue],
            ),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.30),
                blurRadius: 22,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                controller.isLoading.value
                    ? 'Please wait...'
                    : 'Send OTP',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(width: 12),

              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 27,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // SECURITY ILLUSTRATION
  Widget _securityIllustration() {
    return SizedBox(
      height: 210,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 150,
            width: 190,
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

          Transform.rotate(
            angle: 0.10,
            child: Container(
              height: 165,
              width: 92,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  width: 2,
                  color: const Color(0xFFB64CFF),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    purple.withOpacity(0.16),
                    blue.withOpacity(0.06),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: purple.withOpacity(0.25),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 7,
                    child: Container(
                      width: 28,
                      height: 4,
                      decoration: BoxDecoration(
                        color: purple,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),

                  ShaderMask(
                    shaderCallback: (bounds) {
                      return const LinearGradient(
                        colors: [pink, purple, blue],
                      ).createShader(bounds);
                    },
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: Colors.white,
                      size: 75,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 15,
            right: 70,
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
              size: 17,
            ),
          ),
        ],
      ),
    );
  }

  // FOOTER
  Widget _footer() {
    return const Text.rich(
      TextSpan(
        style: TextStyle(
          color: Colors.white38,
          fontSize: 12,
          height: 1.7,
        ),
        children: [
          TextSpan(
            text: 'By continuing, you agree to our\n',
          ),
          TextSpan(
            text: 'Terms of Service',
            style: TextStyle(
              color: Color(0xFFFF35E8),
              decoration: TextDecoration.underline,
            ),
          ),
          TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(
              color: Color(0xFFB52BFF),
              decoration: TextDecoration.underline,
            ),
          ),
          TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}