import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_live/app/routes/app_routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  Timer? _homeTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _logoScale = _controller
        .drive(CurveTween(curve: Curves.easeOutCubic))
        .drive(Tween(begin: 0.92, end: 1.0));
  }

  void _showSplashBeforeOpeningHome() {
    if (_homeTimer != null) return;

    _homeTimer = Timer(const Duration(seconds: 2), () {
      Get.offNamed(AppRoutes.home);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _homeTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080512),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _logoScale,
                  child: Image.asset(
                    'assets/images/home/system_live_logo.png',
                    width: 240,
                    height: 166,
                    fit: BoxFit.contain,
                    semanticLabel: 'System Live',
                    frameBuilder: (context, child, frame, _) {
                      if (frame != null) _showSplashBeforeOpeningHome();
                      return child;
                    },
                    errorBuilder: (context, error, stackTrace) {
                      _showSplashBeforeOpeningHome();
                      return const Center(child: Text('SYSTEM LIVE'));
                    },
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'MADE IN INDIA',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    letterSpacing: 5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  width: 82,
                  height: 3,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFFF9933),
                        Colors.white,
                        Color(0xFF138808),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
