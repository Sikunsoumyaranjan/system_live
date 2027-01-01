import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/app/widgets/entry_design.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const FlutterSecureStorage _storage =
  FlutterSecureStorage();

  Timer? _homeTimer;
  bool _isCheckingSession = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _homeTimer = Timer(
        const Duration(seconds: 2),
        _checkLoginSession,
      );
    });
  }

  Future<void> _checkLoginSession() async {
    if (!mounted || _isCheckingSession) return;

    _isCheckingSession = true;

    try {
      final token = await _storage.read(key: 'auth_token');

      if (!mounted) return;

      if (token != null && token.trim().isNotEmpty) {
        // Existing authenticated or offline demo session.
        Get.offAllNamed(AppRoutes.home);
      } else {
        // No saved session: show login screen.
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (e) {
      if (!mounted) return;

      // If secure storage cannot be read, don't assume
      // the user has a valid authenticated session.
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _homeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EntryScaffold(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.clamp(0.0, 440.0);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 5),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                child: EntryBrand(
                  logoSize: width * .40,
                  fontSize: width * .113,
                ),
              ),

              const Spacer(flex: 1),

              Semantics(
                label: 'Loading System Live',
                child: const Center(
                  child: SizedBox.square(
                    dimension: 49,
                    child: CircularProgressIndicator(
                      color: entryAccent,
                      backgroundColor: Color(0xFFEED8FF),
                      strokeWidth: 5,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 4),
            ],
          );
        },
      ),
    );
  }
}