import 'package:flutter/material.dart';

class SystemLiveWordmark extends StatelessWidget {
  final double fontSize;
  final bool showUnderline;

  const SystemLiveWordmark({
    super.key,
    this.fontSize = 38,
    this.showUnderline = true,
  });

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
                Color(0xFFFF35E8),
                Color(0xFFB52BFF),
                Color(0xFF00DFFF),
              ],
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
              painter: NeonUnderlinePainter(),
            ),
          ),
      ],
    );
  }
}

class NeonUnderlinePainter extends CustomPainter {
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

    final rect = Offset.zero & size;

    final gradient = const LinearGradient(
      colors: [
        Color(0x00FF00D4),
        Color(0xFFFF00D4),
        Color(0xFFB52BFF),
        Color(0xFF00DFFF),
        Color(0x0000C8FF),
      ],
    ).createShader(rect);

    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = gradient
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        8,
      );

    canvas.drawPath(path, glow);

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..shader = gradient;

    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant NeonUnderlinePainter oldDelegate) {
    return false;
  }
}