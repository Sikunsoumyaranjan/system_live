import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/app/widgets/entry_design.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _homeTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _homeTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) Get.offNamed(AppRoutes.onboarding);
      });
    });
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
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
