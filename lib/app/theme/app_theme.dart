import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFF1B1B1B);
  static const Color surface = Color(0xFF1A1030);
  static const Color purple = Color(0xFF9900FF);
  static const Color pink = Color(0xFFFF00B8);
  static const Color blue = Color(0xFF00C8FF);
  static const Color gold = Color(0xFFFFD34E);
}

class AppTheme {
  AppTheme._();

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    primaryColor: AppColors.purple,

    colorScheme: const ColorScheme.dark(
      primary: AppColors.purple,
      secondary: AppColors.pink,
      surface: AppColors.surface,
    ),

    fontFamily: 'Roboto',
    useMaterial3: true,
  );
}