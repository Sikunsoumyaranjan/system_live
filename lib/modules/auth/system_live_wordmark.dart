import 'package:flutter/material.dart';

class SystemLiveWordmark extends StatelessWidget {
  final double fontSize;
  final bool showUnderline;

  const SystemLiveWordmark({
    super.key,
    this.fontSize = 38,
    this.showUnderline = true,
  });

  static const Color pink = Color(0xFFFF4FA3);
  static const Color purple = Color(0xFF9B6BFF);
  static const Color blue = Color(0xFF65B9F8);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return const LinearGradient(
              colors: [
                pink,
                purple,
                blue,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds);
          },
          child: Text(
            'SYSTEM LIVE',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -1.5,
              height: 1.1,
            ),
          ),
        ),
        if (showUnderline)
          SizedBox(
            width: fontSize * 8.1,
            height: fontSize * 0.48,
            child: CustomPaint(
              painter: SystemLiveUnderlinePainter(),
            ),
          ),
      ],
    );
  }
}

class SystemLiveUnderlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.48,
        -size.height * 0.28,
        size.width,
        size.height * 0.82,
      );

    final gradient = const LinearGradient(
      colors: [
        Color(0x00FF4FA3),
        SystemLiveWordmark.pink,
        SystemLiveWordmark.purple,
        SystemLiveWordmark.blue,
        Color(0x0065B9F8),
      ],
    ).createShader(Offset.zero & size);

    // Soft glowing underline
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = gradient
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        7,
      );

    canvas.drawPath(path, glowPaint);

    // Main underline
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..shader = gradient;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(
      covariant SystemLiveUnderlinePainter oldDelegate,
      ) {
    return false;
  }
}