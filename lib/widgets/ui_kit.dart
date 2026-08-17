import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/theme_backdrop.dart';
import '../theme/visuals.dart';

TextStyle kTitle(double size, {Color color = Colors.white, FontWeight weight = FontWeight.w700}) {
  return GoogleFonts.outfit(
    color: color,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: -0.3,
    height: 1.15,
  );
}

TextStyle kBody(double size, {Color color = Colors.white70, FontWeight weight = FontWeight.w600}) {
  return GoogleFonts.nunito(
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: 1.25,
  );
}

class GameBackground extends StatefulWidget {
  const GameBackground({super.key, required this.visuals, required this.child});
  final GameVisuals visuals;
  final Widget child;

  @override
  State<GameBackground> createState() => _GameBackgroundState();
}

class _GameBackgroundState extends State<GameBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.visuals;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [v.bgTop, Color.lerp(v.bgTop, v.bgBottom, 0.45)!, v.bgBottom],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => IgnorePointer(
                child: ThemeBackdrop(visuals: v, t: _c.value),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: child,
    );
    if (onTap == null) return card;
    return PressScale(onTap: onTap!, child: card);
  }
}

class PopupCard extends StatelessWidget {
  const PopupCard({
    super.key,
    required this.visuals,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(22, 24, 22, 18),
  });

  final GameVisuals visuals;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(visuals.bgTop, Colors.white, 0.14)!,
              visuals.bgTop,
              Color.lerp(visuals.bgBottom, const Color(0xFF000000), 0.25)!,
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 30,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

Future<T?> showAppPopup<T>({
  required BuildContext context,
  required GameVisuals visuals,
  required Widget child,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 340),
    pageBuilder: (ctx, a, b) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: PopupCard(visuals: visuals, child: child),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.84, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class PopupScale extends StatelessWidget {
  const PopupScale({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (_, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.82 + (0.18 * t), child: child),
      ),
      child: child,
    );
  }
}

class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 18),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + delay.inMilliseconds),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) {
        final start = delay.inMilliseconds / (520 + delay.inMilliseconds);
        final p = ((t - start) / (1 - start)).clamp(0.0, 1.0);
        return Opacity(
          opacity: p,
          child: Transform.translate(offset: offset * (1 - p), child: child),
        );
      },
      child: child,
    );
  }
}

class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});
  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 1.12).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

class FloatY extends StatefulWidget {
  const FloatY({super.key, required this.child, this.distance = 8});
  final Widget child;
  final double distance;

  @override
  State<FloatY> createState() => _FloatYState();
}

class _FloatYState extends State<FloatY> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, sin(_c.value * pi) * widget.distance - widget.distance / 2),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class CoinBadge extends StatelessWidget {
  const CoinBadge({super.key, required this.coins});
  final int coins;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: Container(
        key: ValueKey(coins),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFFD54F).withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [Color(0xFFFFF3C4), Color(0xFFFFB300)]),
              ),
              child: const Icon(Icons.star_rounded, size: 12, color: Color(0xFF7A4E00)),
            ),
            const SizedBox(width: 6),
            Text('$coins', style: kTitle(14, weight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 44,
    this.highlight = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: highlight ? const Color(0xFFFFD54F) : Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: highlight ? const Color(0xFFFFD54F) : Colors.white.withValues(alpha: 0.14),
          ),
          boxShadow: highlight
              ? [BoxShadow(color: const Color(0xFFFFD54F).withValues(alpha: 0.4), blurRadius: 12)]
              : null,
        ),
        child: Icon(icon, color: highlight ? const Color(0xFF1A1200) : Colors.white, size: size * 0.46),
      ),
    );
  }
}

class GlowButton extends StatelessWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.big = false,
    this.icon,
    this.expand = false,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool big;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: big ? 36 : 20, vertical: big ? 16 : 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(big ? 22 : 16),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(color, Colors.white, 0.22)!, color],
          ),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.36), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: const Color(0xFF1A1200), size: big ? 26 : 18),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: kTitle(big ? 22 : 15, color: const Color(0xFF1A1200), weight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, required this.color});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(child: child);
  }
}

class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 28, this.animated = false});
  final int stars;
  final double size;
  final bool animated;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          animated
              ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: i < stars ? 1 : 0.35),
                  duration: Duration(milliseconds: 420 + i * 180),
                  curve: Curves.elasticOut,
                  builder: (_, t, _) => Transform.scale(
                    scale: t,
                    child: Icon(
                      i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: i < stars ? const Color(0xFFFFD54F) : Colors.white24,
                      size: size,
                    ),
                  ),
                )
              : Icon(
                  i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: i < stars ? const Color(0xFFFFD54F) : Colors.white24,
                  size: size,
                ),
      ],
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, required this.color});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 8,
        child: Stack(
          children: [
            Container(color: Colors.white.withValues(alpha: 0.12)),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, t, _) => FractionallySizedBox(
                widthFactor: t,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [color, Color.lerp(color, Colors.white, 0.35)!]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BannerAdSlot extends StatelessWidget {
  const BannerAdSlot({super.key, required this.visible});
  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      height: 44,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text('Ad', style: kBody(12, color: Colors.white38)),
    );
  }
}

class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});
  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController c;

  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, _) => CustomPaint(
        painter: _ConfettiPainter(c.value),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xFFE53935),
      Color(0xFF1E88E5),
      Color(0xFFFFD54F),
      Color(0xFF43A047),
      Color(0xFFEC407A),
    ];
    final local = Random(12);
    for (var i = 0; i < 52; i++) {
      final x = local.nextDouble() * size.width;
      final y = -20 + t * (size.height + 80) * (0.55 + local.nextDouble() * 0.7);
      final paint = Paint()..color = colors[i % colors.length];
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 10 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 8, height: 14),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

PageRoute<void> fadeRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, a, b) => page,
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, anim, secondary, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}
