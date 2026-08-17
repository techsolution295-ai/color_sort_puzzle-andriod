import 'package:flutter/material.dart';

import '../theme/visuals.dart';
import 'glossy_ball.dart';

class GlassTube extends StatelessWidget {
  const GlassTube({
    super.key,
    required this.balls,
    required this.capacity,
    required this.visuals,
    required this.selected,
    required this.hinted,
    required this.showPattern,
    required this.premiumBalls,
    required this.width,
    required this.height,
    this.bounce = 0,
  });

  final List<int> balls;
  final int capacity;
  final GameVisuals visuals;
  final bool selected;
  final bool hinted;
  final bool showPattern;
  final bool premiumBalls;
  final double width;
  final double height;
  final double bounce;

  @override
  Widget build(BuildContext context) {
    final lip = width * 0.30;
    final base = width * 0.18;
    final innerH = (height - lip - base).clamp(capacity * 28.0, height);
    final slot = innerH / capacity;
    final ballSize = (width * 0.66).clamp(12.0, slot * 0.9);

    return RepaintBoundary(
      child: Transform.translate(
        offset: Offset(0, bounce),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CustomPaint(
                size: Size(width, height),
                painter: _TubePainter(
                  visuals: visuals,
                  selected: selected,
                  hinted: hinted,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: lip, bottom: base),
                child: ClipPath(
                  clipper: const _TubeInnerClipper(),
                  child: SizedBox(
                    height: innerH,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (var i = balls.length - 1; i >= 0; i--)
                          SizedBox(
                            height: slot,
                            child: Center(
                              child: GlossyBall(
                                colorIndex: balls[i],
                                size: ballSize,
                                showPattern: showPattern,
                                premiumShine: premiumBalls,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TubeInnerClipper extends CustomClipper<Path> {
  const _TubeInnerClipper();

  @override
  Path getClip(Size size) {
    final inset = size.width * 0.05;
    final r = (size.width - inset * 2) * 0.46;
    return Path()
      ..moveTo(inset, 0)
      ..lineTo(inset, size.height - r)
      ..quadraticBezierTo(inset, size.height, size.width / 2, size.height)
      ..quadraticBezierTo(size.width - inset, size.height, size.width - inset, size.height - r)
      ..lineTo(size.width - inset, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

Path _tubeBody(Size size, {double inset = 0}) {
  final left = size.width * 0.16 + inset;
  final right = size.width * 0.84 - inset;
  final top = size.width * 0.18 + inset * 0.2;
  final r = (right - left) * 0.48;
  return Path()
    ..moveTo(left, top)
    ..lineTo(left, size.height - r)
    ..quadraticBezierTo(left, size.height - inset, size.width / 2, size.height - inset)
    ..quadraticBezierTo(right, size.height - inset, right, size.height - r)
    ..lineTo(right, top)
    ..close();
}

class _TubePainter extends CustomPainter {
  _TubePainter({
    required this.visuals,
    required this.selected,
    required this.hinted,
  });

  final GameVisuals visuals;
  final bool selected;
  final bool hinted;

  @override
  void paint(Canvas canvas, Size size) {
    final body = _tubeBody(size);
    final inner = _tubeBody(size, inset: 2.4);
    final rimColor = selected
        ? visuals.playCta
        : hinted
            ? visuals.accent2
            : visuals.tubeRim;

    if (selected) {
      canvas.drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..color = visuals.playCta.withValues(alpha: 0.32),
      );
    }

    canvas.drawShadow(body, Colors.black, selected ? 10 : 5, false);

    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.16),
          visuals.tubeGlass.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.05),
          Colors.black.withValues(alpha: 0.12),
        ],
        stops: const [0, 0.28, 0.72, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(body, fill);

    final innerShade = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.black.withValues(alpha: 0.18),
          Colors.transparent,
          Colors.black.withValues(alpha: 0.14),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(inner, innerShade);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 2.6 : 1.8
      ..color = rimColor.withValues(alpha: selected ? 1 : 0.85);
    canvas.drawPath(body, stroke);

    final shine = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(size.width * 0.2, size.width * 0.2, size.width * 0.16, size.height * 0.62));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.22, size.width * 0.22, size.width * 0.13, size.height * 0.52),
        const Radius.circular(18),
      ),
      shine,
    );

    final lipY = size.width * 0.11;
    final lip = RRect.fromLTRBR(
      size.width * 0.08,
      lipY - 3.5,
      size.width * 0.92,
      lipY + 5.5,
      const Radius.circular(8),
    );
    canvas.drawRRect(
      lip,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(rimColor, Colors.white, 0.45)!,
            rimColor,
            Color.lerp(rimColor, Colors.black, 0.2)!,
          ],
        ).createShader(lip.outerRect),
    );
    canvas.drawRRect(
      lip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.55),
    );

    final mouth = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.22);
    canvas.drawLine(
      Offset(size.width * 0.2, size.width * 0.2),
      Offset(size.width * 0.8, size.width * 0.2),
      mouth,
    );
  }

  @override
  bool shouldRepaint(covariant _TubePainter old) =>
      old.selected != selected || old.hinted != hinted || old.visuals.id != visuals.id;
}
