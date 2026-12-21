import 'package:flutter/material.dart';

class Responsive {
  static double width(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static double scale(BuildContext context) {
    return (width(context) / 390).clamp(0.85, 1.20);
  }

  static double font(BuildContext context, double size) {
    return size * scale(context);
  }

  static double space(BuildContext context, double size) {
    return size * scale(context);
  }

  static bool isSmall(BuildContext context) =>
      width(context) < 360;

  static bool isTablet(BuildContext context) =>
      width(context) >= 600;

  static int gridCount(BuildContext context) {
    final w = width(context);

    if (w >= 700) return 4;
    if (w >= 450) return 3;
    return 2;
  }
}