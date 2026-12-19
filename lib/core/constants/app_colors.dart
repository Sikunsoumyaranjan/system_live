import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const background = Color(0xFF080510);
  static const surface = Color(0xFF171020);
  static const card = Color(0xFF21152E);

  static const pink = Color(0xFFFF00B8);
  static const purple = Color(0xFF9900FF);
  static const blue = Color(0xFF00C8FF);
  static const gold = Color(0xFFFFD34E);

  static const white = Colors.white;
  static const muted = Color(0xFFAAA0B7);

  static const brandGradient = LinearGradient(
    colors: [pink, purple, blue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}