import 'dart:math';

import 'package:flutter/material.dart';

import 'visuals.dart';

class ThemeBackdrop extends StatelessWidget {
  const ThemeBackdrop({super.key, required this.visuals, required this.t, this.compact = false});

  final GameVisuals visuals;
  final double t;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ThemePainter(visuals, t, compact),
      child: const SizedBox.expand(),
    );
  }
}

class _ThemePainter extends CustomPainter {
  _ThemePainter(this.v, this.t, this.compact);
  final GameVisuals v;
  final double t;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    if (!size.isFinite || size.width < 1 || size.height < 1) return;
    switch (v.id) {
      case ThemeId.oceanBlue:
        _ocean(canvas, size);
      case ThemeId.candy:
        _candy(canvas, size);
      case ThemeId.sunset:
        _sunset(canvas, size);
      case ThemeId.neon:
        _neon(canvas, size);
      case ThemeId.galaxy:
        _galaxy(canvas, size);
      case ThemeId.forest:
        _forest(canvas, size);
      case ThemeId.fire:
        _fire(canvas, size);
      case ThemeId.gold:
        _gold(canvas, size);
      case ThemeId.crystal:
        _crystal(canvas, size);
      case ThemeId.classicPurple:
        _classic(canvas, size);
    }
  }

  void _classic(Canvas canvas, Size size) {
    _blob(canvas, Offset(size.width * 0.85, size.height * 0.08 + t * 20), 180, v.accent, 0.28);
    _blob(canvas, Offset(size.width * 0.1, size.height * 0.72 - t * 16), 210, v.accent2, 0.22);
    _blob(canvas, Offset(size.width * 0.55, size.height * 0.4), 90, v.playCta, 0.08);
  }

  void _ocean(Canvas canvas, Size size) {
    _blob(canvas, Offset(size.width * 0.2, size.height * 0.15), 160, v.accent, 0.2);
    for (var i = 0; i < 5; i++) {
      final y = size.height * 0.45 + i * 38 + sin(t * pi + i) * 10;
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Color.lerp(v.accent, v.accent2, i / 5)!.withValues(alpha: 0.22);
      final path = Path()..moveTo(-20, y);
      for (var x = 0.0; x <= size.width + 40; x += 16) {
        path.lineTo(x, y + sin((x / 40) + t * 4 + i) * 9);
      }
      canvas.drawPath(path, p);
    }
    final bubble = Paint()..color = v.accent.withValues(alpha: 0.18);
    final rng = Random(4);
    for (var i = 0; i < 14; i++) {
      final x = rng.nextDouble() * size.width;
      final y = (rng.nextDouble() * size.height + t * 80) % size.height;
      canvas.drawCircle(Offset(x, y), 4 + rng.nextDouble() * 8, bubble);
    }
  }

  void _candy(Canvas canvas, Size size) {
    final rng = Random(11);
    for (var i = 0; i < 18; i++) {
      final c = i.isEven ? v.accent : v.accent2;
      final x = rng.nextDouble() * size.width;
      final y = (rng.nextDouble() * size.height + t * 30) % size.height;
      canvas.drawCircle(Offset(x, y), 10 + rng.nextDouble() * 16, Paint()..color = c.withValues(alpha: 0.22));
    }
    _blob(canvas, Offset(size.width * 0.8, 40), 150, v.playCta, 0.12);
  }

  void _sunset(Canvas canvas, Size size) {
    _blob(canvas, Offset(size.width * 0.5, size.height * 0.78), 220, v.bgBottom, 0.55);
    _blob(canvas, Offset(size.width * 0.5, size.height * 0.72), 90, v.playCta, 0.35);
    _blob(canvas, Offset(size.width * 0.15, size.height * 0.2), 120, v.accent, 0.18);
  }

  void _neon(Canvas canvas, Size size) {
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = v.accent2.withValues(alpha: 0.12);
    const step = 36.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    _blob(canvas, Offset(size.width * 0.8, 80 + t * 20), 140, v.accent, 0.28);
    _blob(canvas, Offset(40, size.height * 0.7), 160, v.accent2, 0.22);
  }

  void _galaxy(Canvas canvas, Size size) {
    final rng = Random(21);
    for (var i = 0; i < (compact ? 28 : 70); i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final a = 0.25 + 0.55 * (0.5 + 0.5 * sin(t * pi * 2 + i));
      canvas.drawCircle(Offset(x, y), rng.nextDouble() * 1.8 + 0.6, Paint()..color = Colors.white.withValues(alpha: a));
    }
    _blob(canvas, Offset(size.width * 0.75, size.height * 0.2), 180, v.accent, 0.28);
    _blob(canvas, Offset(size.width * 0.2, size.height * 0.65), 200, v.accent2, 0.22);
  }

  void _forest(Canvas canvas, Size size) {
    _blob(canvas, Offset(size.width * 0.2, size.height * 0.25), 170, v.accent2, 0.22);
    _blob(canvas, Offset(size.width * 0.85, size.height * 0.7), 190, v.accent, 0.2);
    final rng = Random(8);
    final leaf = Paint()..color = v.accent.withValues(alpha: 0.16);
    for (var i = 0; i < 16; i++) {
      final x = rng.nextDouble() * size.width;
      final y = (rng.nextDouble() * size.height + t * 24) % size.height;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(i * 0.4);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 18, height: 10), leaf);
      canvas.restore();
    }
  }

  void _fire(Canvas canvas, Size size) {
    _blob(canvas, Offset(size.width * 0.5, size.height * 0.95), 260, v.bgBottom, 0.5);
    _blob(canvas, Offset(size.width * 0.4, size.height * 0.85), 140, v.accent, 0.28);
    final rng = Random(3);
    for (var i = 0; i < 20; i++) {
      final x = rng.nextDouble() * size.width;
      final rise = (rng.nextDouble() + t) % 1.0;
      final y = size.height - rise * size.height * 0.7;
      canvas.drawCircle(
        Offset(x, y),
        3 + rng.nextDouble() * 5,
        Paint()..color = (i.isEven ? v.accent : v.playCta).withValues(alpha: 0.28 * (1 - rise)),
      );
    }
  }

  void _gold(Canvas canvas, Size size) {
    _blob(canvas, Offset(size.width * 0.5, size.height * 0.3), 200, v.accent, 0.2);
    final rng = Random(15);
    for (var i = 0; i < 22; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final p = Paint()
        ..color = v.playCta.withValues(alpha: 0.18 + 0.2 * sin(t * pi + i))
        ..strokeWidth = 1.4;
      canvas.drawLine(Offset(x - 5, y), Offset(x + 5, y), p);
      canvas.drawLine(Offset(x, y - 5), Offset(x, y + 5), p);
    }
  }

  void _crystal(Canvas canvas, Size size) {
    _blob(canvas, Offset(size.width * 0.7, 60), 170, v.accent, 0.25);
    _blob(canvas, Offset(30, size.height * 0.7), 180, v.accent2, 0.2);
    final rng = Random(19);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = v.accent.withValues(alpha: 0.2);
    for (var i = 0; i < 10; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = 10 + rng.nextDouble() * 16;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 0.4 + i);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCircle(center: Offset.zero, radius: r), const Radius.circular(4)), p);
      canvas.restore();
    }
  }

  void _blob(Canvas canvas, Offset c, double r, Color color, double a) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: a), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  bool shouldRepaint(covariant _ThemePainter old) => old.v.id != v.id || old.t != t;
}
