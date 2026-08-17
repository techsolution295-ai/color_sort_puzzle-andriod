import 'package:flutter/material.dart';

import '../theme/visuals.dart';

class GlossyBall extends StatelessWidget {
  const GlossyBall({
    super.key,
    required this.colorIndex,
    required this.size,
    this.showPattern = false,
    this.premiumShine = false,
  });

  final int colorIndex;
  final double size;
  final bool showPattern;
  final bool premiumShine;

  @override
  Widget build(BuildContext context) {
    final look = GameVisuals.ball(colorIndex);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BallPainter(
          color: look.color,
          symbol: showPattern ? look.symbol : null,
          premium: premiumShine,
        ),
      ),
    );
  }
}

class _BallPainter extends CustomPainter {
  _BallPainter({required this.color, this.symbol, required this.premium});
  final Color color;
  final String? symbol;
  final bool premium;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 1.2;
    final rect = Rect.fromCircle(center: c, radius: r);

    final shadow = Paint()..color = Colors.black.withValues(alpha: 0.22);
    canvas.drawOval(Rect.fromCenter(center: Offset(c.dx, c.dy + r * 0.62), width: r * 1.35, height: r * 0.28), shadow);

    final body = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.32, -0.42),
        radius: 1.05,
        colors: [
          Color.lerp(color, Colors.white, 0.55)!,
          Color.lerp(color, Colors.white, 0.12)!,
          color,
          Color.lerp(color, const Color(0xFF1A0A12), 0.38)!,
        ],
        stops: const [0.0, 0.28, 0.62, 1],
      ).createShader(rect);
    canvas.drawCircle(c, r, body);

    final ao = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.15, 0.72),
        radius: 0.7,
        colors: [
          Color.lerp(color, Colors.black, 0.55)!.withValues(alpha: 0.55),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawCircle(c, r, ao);

    final band = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.16),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0.32, 0.48, 0.62],
      ).createShader(rect);
    canvas.drawCircle(c, r, band);

    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..shader = SweepGradient(
        colors: [
          Color.lerp(color, Colors.white, 0.55)!.withValues(alpha: 0.55),
          Color.lerp(color, Colors.black, 0.4)!.withValues(alpha: 0.2),
          Color.lerp(color, Colors.white, 0.35)!.withValues(alpha: 0.4),
        ],
      ).createShader(rect);
    canvas.drawCircle(c, r - 0.8, rim);

    final spec = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0, 0.35, 1],
      ).createShader(Rect.fromCircle(
        center: Offset(c.dx - r * 0.34, c.dy - r * 0.4),
        radius: r * 0.38,
      ));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - r * 0.3, c.dy - r * 0.38),
        width: r * 0.52,
        height: r * 0.36,
      ),
      spec,
    );

    final glint = Paint()..color = Colors.white.withValues(alpha: 0.7);
    canvas.drawCircle(Offset(c.dx - r * 0.18, c.dy - r * 0.48), r * 0.07, glint);

    if (premium) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.75);
      canvas.drawCircle(c, r - 2.2, ring);
    }

    if (symbol != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: symbol,
          style: TextStyle(
            fontSize: size.width * 0.34,
            color: Colors.white.withValues(alpha: 0.9),
            fontWeight: FontWeight.w800,
            shadows: const [Shadow(blurRadius: 5, color: Colors.black54)],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _BallPainter old) =>
      old.color != color || old.symbol != symbol || old.premium != premium;
}
