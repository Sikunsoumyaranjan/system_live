import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/core/constants/app_colors.dart';
import 'package:system_live/modules/auth/controller/login_controller.dart';
import 'package:system_live/modules/auth/controller/otp_controller.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 38, 24, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const EntryBrand(logoSize: 99, fontSize: 29),
                const SizedBox(height: 24),
                const Text(
                  'Login to Continue',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: entryInk,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Get into live streaming, chat and start earning with creators.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 22),
                _phoneField(),
                const SizedBox(height: 15),
                Obx(
                  () => EntryButton(
                    label: 'Continue with Phone',
                    busy: controller.isLoading.value,
                    onPressed: controller.sendOtp,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(child: Divider(color: Color(0xFFCABDD8))),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            color: entryInk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Color(0xFFCABDD8))),
                    ],
                  ),
                ),
                Tooltip(
                  message: 'Google sign-in is unavailable',
                  child: OutlinedButton.icon(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      disabledForegroundColor: AppColors.textSecondary,
                      minimumSize: const Size.fromHeight(48),
                      side: const BorderSide(color: Color(0xFFD9C8E7)),
                    ),
                    icon: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: const SweepGradient(
                        colors: [
                          Color(0xFF4285F4),
                          Color(0xFF34A853),
                          Color(0xFFFBBC05),
                          Color(0xFFEA4335),
                          Color(0xFF4285F4),
                        ],
                      ).createShader,
                      child: const Text(
                        'G',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    label: const Text(
                      'Continue with Google',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Image.asset(
                  'assets/images/login/reference_login.png',
                  height: 121,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
                if (OtpController.previewEnabled)
                  TextButton(
                    onPressed: () => Get.toNamed(
                      AppRoutes.otp,
                      arguments: {'preview': true, 'phone': '+91 ••••• •••••'},
                    ),
                    child: const Text('Preview OTP screen'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _phoneField() {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: const BorderSide(color: Color(0xFFDCC2F2)),
    );
    return TextField(
      controller: controller.phoneController,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      onSubmitted: (_) => controller.sendOtp(),
      style: const TextStyle(color: entryInk, fontSize: 16),
      decoration: InputDecoration(
        hintText: 'Enter mobile number',
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 15,
        ),
        filled: true,
        fillColor: const Color(0xFFFDF5FF),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: entryAccent, width: 1.4),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 44),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 14, right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.phone_android_rounded, color: entryAccent, size: 19),
              SizedBox(width: 9),
              Text(
                '+91',
                style: TextStyle(color: entryInk, fontWeight: FontWeight.w700),
              ),
              SizedBox(width: 10),
              SizedBox(
                height: 24,
                child: VerticalDivider(width: 1, color: Color(0xFFCDBCDD)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
