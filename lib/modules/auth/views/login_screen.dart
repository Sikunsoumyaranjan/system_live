import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:system_live/modules/auth/controller/login_controller.dart';
import 'package:system_live/modules/auth/system_live_wordmark.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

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
                    const SizedBox(height: 24),

                    const SystemLiveWordmark(
                      fontSize: 34,
                      showUnderline: true,
                    ),

                    const SizedBox(height: 45),

                    _illustration(),

                    const SizedBox(height: 30),

                    const Text(
                      'Welcome to',
                      style: TextStyle(
                        color: navy,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'SYSTEM LIVE',
                      style: TextStyle(
                        color: purple,
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Enter your mobile number to connect\n'
                          'with creators and join the community.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondary,
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 35),

                    _phoneInput(),

                    const SizedBox(height: 22),

                    _sendOtpButton(),

                    const SizedBox(height: 25),

                    _secureNote(),

                    const SizedBox(height: 30),

                    _footer(),

                    const SizedBox(height: 25),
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

  Widget _illustration() {
    return Container(
      height: 175,
      width: 175,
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
            blurRadius: 35,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 115,
            width: 82,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(
                color: purple.withOpacity(0.25),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: pink.withOpacity(0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.phone_android_rounded,
                  size: 42,
                  color: purple,
                ),
                SizedBox(height: 8),
                Icon(
                  Icons.verified_rounded,
                  size: 28,
                  color: pink,
                ),
              ],
            ),
          ),
          const Positioned(
            top: 22,
            right: 25,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: pink,
              size: 25,
            ),
          ),
          const Positioned(
            bottom: 25,
            left: 23,
            child: Icon(
              Icons.favorite_rounded,
              color: purple,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _phoneInput() {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: purple.withOpacity(0.25),
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text(
            '🇮🇳',
            style: TextStyle(fontSize: 23),
          ),
          const SizedBox(width: 9),
          const Text(
            '+91',
            style: TextStyle(
              color: navy,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 9),
          Container(
            height: 30,
            width: 1,
            color: const Color(0xFFE8E3EF),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller.phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              maxLength: 10,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              style: const TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
              decoration: const InputDecoration(
                hintText: 'Mobile number',
                hintStyle: TextStyle(
                  color: Color(0xFFB2ADBD),
                  fontSize: 16,
                  letterSpacing: 0,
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

  Widget _sendOtpButton() {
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
                color: purple.withOpacity(0.23),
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
                  : controller.sendOtp,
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
                      'Continue with OTP',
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

  Widget _secureNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.lock_rounded,
          color: Color(0xFF8D7AAE),
          size: 16,
        ),
        const SizedBox(width: 7),
        Text(
          'Your number is safe and secure',
          style: TextStyle(
            color: secondary.withOpacity(0.9),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _footer() {
    return const Text.rich(
      TextSpan(
        style: TextStyle(
          color: secondary,
          fontSize: 12,
          height: 1.7,
        ),
        children: [
          TextSpan(text: 'By continuing, you agree to our\n'),
          TextSpan(
            text: 'Terms of Service',
            style: TextStyle(
              color: purple,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
          TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(
              color: pink,
              fontWeight: FontWeight.w700,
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