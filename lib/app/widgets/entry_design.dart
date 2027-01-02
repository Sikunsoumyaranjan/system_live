import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:system_live/core/constants/app_colors.dart';

const entryInk = Color(0xFF101736);
const entryAccent = Color(0xFF850BE9);
const entryGradient = LinearGradient(
  colors: [Color(0xFFF20CBB), Color(0xFF7809EE)],
);
const _entryBackgroundGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFFF4FD), Colors.white, Color(0xFFFFF0FC)],
  stops: [0, .53, 1],
);

class EntryScaffold extends StatelessWidget {
  const EntryScaffold({
    super.key,
    required this.child,
    this.showTopWave = true,
    this.showBottomWave = true,
    this.backgroundGradient = _entryBackgroundGradient,
  });

  final Widget child;
  final bool showTopWave;
  final bool showBottomWave;
  final Gradient backgroundGradient;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SizedBox.expand(
          child: CustomPaint(
            painter: _EntryWaves(
              showTopWave: showTopWave,
              showBottomWave: showBottomWave,
              backgroundGradient: backgroundGradient,
            ),
            child: SafeArea(child: child),
          ),
        ),
      ),
    );
  }
}

class _EntryWaves extends CustomPainter {
  const _EntryWaves({
    required this.showTopWave,
    required this.showBottomWave,
    required this.backgroundGradient,
  });

  final bool showTopWave;
  final bool showBottomWave;
  final Gradient backgroundGradient;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()..shader = backgroundGradient.createShader(bounds),
    );

    canvas.save();
    canvas.clipRect(bounds);
    canvas.scale(size.width, size.height);
    if (showTopWave) _corner(canvas);
    if (showBottomWave) {
      canvas.translate(1, 1);
      canvas.rotate(3.141592653589793);
      canvas.scale(1.27, showTopWave ? .74 : .57);
      _corner(canvas);
    }
    canvas.restore();
  }

  void _corner(Canvas canvas) {
    final outer = Path()
      ..moveTo(0, 0)
      ..lineTo(.94, 0)
      ..cubicTo(.70, .022, .36, .13, 0, .29)
      ..close();
    final middle = Path()
      ..moveTo(0, 0)
      ..lineTo(.68, 0)
      ..cubicTo(.57, .082, .28, .173, 0, .245)
      ..close();
    final highlight = Path()
      ..moveTo(0, 0)
      ..lineTo(.51, 0)
      ..cubicTo(.35, .083, .16, .197, 0, .208)
      ..close();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x0BFFA9FA), Color(0x48E797FF), Color(0x00F8CDFF)],
        ).createShader(const Rect.fromLTWH(0, 0, .94, .36)),
    );
    canvas.drawPath(
      middle,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x00FFFFFF), Color(0x52B349F6), Color(0x0AF7A5FF)],
        ).createShader(const Rect.fromLTWH(0, 0, .68, .34)),
    );
    canvas.drawPath(
      highlight,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFAFE), Color(0xCCFFF3FD), Color(0x08FFFFFF)],
        ).createShader(const Rect.fromLTWH(0, 0, .51, .29)),
    );
  }

  @override
  bool shouldRepaint(_EntryWaves oldDelegate) =>
      showTopWave != oldDelegate.showTopWave ||
      showBottomWave != oldDelegate.showBottomWave ||
      backgroundGradient != oldDelegate.backgroundGradient;
}

class EntryBrand extends StatelessWidget {
  const EntryBrand({
    super.key,
    this.logoSize = 138,
    this.fontSize = 32,
    this.compact = false,
  });

  final double logoSize;
  final double fontSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/creators/system_live_logo.png',
      width: logoSize,
      height: logoSize,
      excludeFromSemantics: true,
      fit: BoxFit.contain,
    );
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'SYSTEM ',
          style: TextStyle(
            color: entryInk,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            height: 1.1,
          ),
        ),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: entryGradient.createShader,
          child: Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      label: 'System Live',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: compact
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [logo, const SizedBox(width: 6), title],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  logo,
                  const SizedBox(height: 7),
                  title,
                  const SizedBox(height: 5),
                  const Text(
                    'Live  •  Chat  •  Earn',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 17,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class EntryButton extends StatelessWidget {
  const EntryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: entryGradient,
        borderRadius: BorderRadius.circular(30),
      ),
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: busy ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
          ),
          child: busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Icon(Icons.arrow_forward_rounded, size: 22),
                  ],
                ),
        ),
      ),
    );
  }
}
