import 'dart:async';
import 'package:flutter/material.dart';
import 'package:system_live/modules/home/home_screen.dart';
import 'package:system_live/modules/onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _brandOpacity;
  late Animation<double> _brandSlide;
  late Animation<double> _taglineOpacity;
  late Animation<double> _iconScale;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5500),
    );

    _logoScale = Tween<double>(
      begin: 0.2,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.40,
            curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.10, 0.30),
    );

    _brandOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.40, 0.58),
    );

    _brandSlide = Tween<double>(
      begin: 35,
      end: 0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.40, 0.65,
            curve: Curves.easeOutCubic),
      ),
    );

    _taglineOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.62, 0.78),
    );

    _iconScale = Tween<double>(
      begin: 1.0,
      end: 0.35,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.80, 0.98,
            curve: Curves.easeInOutCubic),
      ),
    );

    _startAnimation();
  }

  Future<void> _startAnimation() async {
    await _controller.forward();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, __, ___) => const OnboardingScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _logo({double size = 145}) {
    return Image.asset(
      'assets/images/system_live_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) {
        return const Icon(
          Icons.play_circle_fill,
          size: 120,
          color: Color(0xFFB7FF36),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Center(
            child: Stack(
              alignment: Alignment.center,
              children: [

                // Initial glowing logo
                Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                    scale: _logoScale.value,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFB7FF36)
                                .withOpacity(0.16),
                            blurRadius: 65,
                            spreadRadius: 15,
                          ),
                        ],
                      ),
                      child: _logo(),
                    ),
                  ),
                ),

                // Brand reveal
                Opacity(
                  opacity: _brandOpacity.value,
                  child: Transform.translate(
                    offset: Offset(_brandSlide.value, 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _logo(size: 105),

                        const SizedBox(width: 12),

                        const Text(
                          'SYSTEM',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),

                        const Text(
                          ' LIVE',
                          style: TextStyle(
                            color: Color(0xFFB7FF36),
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Made in India
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.56,
                  child: Opacity(
                    opacity: _taglineOpacity.value,
                    child: Column(
                      children: [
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

                // Final app icon scale animation
                if (_controller.value >= 0.80)
                  Transform.scale(
                    scale: _iconScale.value,
                    child: Container(
                      width: 145,
                      height: 145,
                      decoration: BoxDecoration(
                        color: const Color(0xFF101010),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFFB7FF36),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFB7FF36)
                                .withOpacity(0.35),
                            blurRadius: 30,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: _logo(size: 125),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
