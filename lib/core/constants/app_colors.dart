import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Main backgrounds
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFAFD);
  static const Color card = Color(0xFFFFFFFF);

  // Brand colors
  static const Color pink = Color(0xFFFF4FA3);
  static const Color purple = Color(0xFF9855E8);
  static const Color blue = Color(0xFF55B9F5);
  static const Color gold = Color(0xFFFFC857);

  // Text colors
  static const Color white = Colors.white;
  static const Color textPrimary = Color(0xFF24152F);
  static const Color textSecondary = Color(0xFF81758D);
  static const Color muted = Color(0xFFAAA0B7);

  // Supporting colors
  static const Color border = Color(0xFFEDE2F2);
  static const Color lightPink = Color(0xFFFFEDF5);
  static const Color lightPurple = Color(0xFFF2EAFE);

  static const Color success = Color(0xFF24B47E);
  static const Color error = Color(0xFFE74765);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    colors: [
      pink,
      purple,
      blue,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bannerGradient = LinearGradient(
    colors: [
      Color(0xFFFF70B7),
      Color(0xFFAC69EC),
      Color(0xFF7B8FF5),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [
      Color(0xFFFFF0F7),
      Color(0xFFF3ECFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}