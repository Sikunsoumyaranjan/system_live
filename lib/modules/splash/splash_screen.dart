import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/core/constants/app_colors.dart';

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
  bool _navigationStarted = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _logoScale = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
    _startNavigationTimer();
  }

  void _startNavigationTimer() {
    if (_navigationStarted) return;

    _navigationStarted = true;

    _homeTimer = Timer(
      const Duration(seconds: 2),
          () {
        if (mounted) {
          Get.offNamed(AppRoutes.home);
        }
      },
    );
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
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.cardGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -90,
                right: -80,
                child: _glowCircle(
                  size: 230,
                  color: AppColors.pink.withOpacity(0.10),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -90,
                child: _glowCircle(
                  size: 250,
                  color: AppColors.purple.withOpacity(0.10),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _logoScale,
                        child: Image.asset(
                          'assets/images/home/system_live_logo.png',
                          width: 230,
                          height: 166,
                          fit: BoxFit.contain,
                          semanticLabel: 'SYSTEM LIVE',
                          errorBuilder: (
                              context,
                              error,
                              stackTrace,
                              ) {
                            return const Icon(
                              Icons.play_circle_fill_rounded,
                              size: 110,
                              color: AppColors.purple,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'SYSTEM LIVE',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'CONNECT • CREATE • GO LIVE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 28),

                      Container(
                        width: 90,
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'MADE IN INDIA',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          letterSpacing: 4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 38),

                      const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.purple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glowCircle({
    required double size,
    required Color color,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}