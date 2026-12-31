import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/core/constants/app_colors.dart';
import 'package:system_live/modules/auth/controller/otp_controller.dart';

class OtpScreen extends GetView<OtpController> {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 9, 20, 22),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: ActionIconTheme(
                    data: ActionIconThemeData(
                      backButtonIconBuilder: (_) =>
                          const Icon(Icons.chevron_left_rounded, size: 30),
                    ),
                    child: const BackButton(color: entryInk),
                  ),
                ),
                const EntryBrand(compact: true, logoSize: 39, fontSize: 24),
                const SizedBox(height: 29),
                const Text(
                  'Verify OTP',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: entryInk,
                    fontSize: 35,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  controller.isPreview
                      ? 'Try the six-digit code field'
                      : 'Enter the 6-digit code sent to',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF3C3B5A),
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 3),
                Obx(
                  () => Text(
                    _displayPhone(controller.phoneNumber.value),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: entryInk,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  child: _codeField(),
                ),
                const SizedBox(height: 27),
                if (controller.isPreview)
                  const Text(
                    'Preview only · No SMS sent',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  )
                else
                  _resend(),
                const SizedBox(height: 23),
                Obx(
                  () => EntryButton(
                    label: 'Verify',
                    busy: controller.isLoading.value,
                    onPressed: controller.isPreview
                        ? null
                        : controller.verifyOtp,
                  ),
                ),
                const SizedBox(height: 23),
                Image.asset(
                  'assets/images/otp/reference_envelope.png',
                  height: 178,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _displayPhone(String phone) {
    final localNumber = RegExp(r'^\+91(\d{5})(\d{5})$').firstMatch(phone);
    if (localNumber != null) {
      return '+91 ${localNumber[1]} ${localNumber[2]}';
    }
    return phone.isEmpty ? 'your mobile number' : phone;
  }

  Widget _codeField() => SizedBox(
    height: 56,
    child: Stack(
      children: [
        Obx(() {
          final code = controller.otp.value;
          return Row(
            children: [
              for (var index = 0; index < 6; index++)
                Expanded(
                  child: Container(
                    key: ValueKey('otp-box-$index'),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFBEEFC),
                      border: Border.all(
                        color: index < code.length
                            ? entryAccent
                            : const Color(0xFFC666EB),
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        index < code.length ? code[index] : '',
                        style: const TextStyle(
                          color: entryInk,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        }),
        Positioned.fill(
          child: TextField(
            controller: controller.otpController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            onChanged: controller.onOtpChanged,
            onSubmitted: (_) => controller.verifyOtp(),
            showCursor: false,
            style: const TextStyle(color: Colors.transparent),
            decoration: const InputDecoration(
              labelText: '6-digit verification code',
              labelStyle: TextStyle(color: Colors.transparent),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _resend() => Obx(() {
    final remaining = controller.secondsRemaining.value;
    if (remaining == 0) {
      return Center(
        child: TextButton(
          onPressed: controller.isResending.value ? null : controller.resendOtp,
          child: Text(controller.isResending.value ? 'Sending…' : 'Resend OTP'),
        ),
      );
    }
    return Center(
      child: Text.rich(
        TextSpan(
          text: 'Resend OTP in ',
          children: [
            TextSpan(
              text: '00:${remaining.toString().padLeft(2, '0')}',
              style: const TextStyle(
                color: Color(0xFFD419B8),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        style: const TextStyle(color: Color(0xFF3C3B5A), fontSize: 16),
      ),
    );
  });
}
