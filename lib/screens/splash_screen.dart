import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../theme/visuals.dart';
import '../widgets/ui_kit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _idle;
  late final AnimationController _exit;

  late final Animation<double> _glow;
  late final Animation<double> _title;
  late final Animation<double> _tagline;
  late final Animation<double> _loader;

  Timer? _minTimer;
  bool _minElapsed = false;
  bool _closing = false;
  bool _precacheStarted = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
    _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
    _exit = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

    _glow = CurvedAnimation(parent: _intro, curve: const Interval(0.0, 0.45, curve: Curves.easeOut));
    _title = CurvedAnimation(parent: _intro, curve: const Interval(0.28, 0.72, curve: Curves.easeOutCubic));
    _tagline = CurvedAnimation(parent: _intro, curve: const Interval(0.42, 0.84, curve: Curves.easeOutCubic));
    _loader = CurvedAnimation(parent: _intro, curve: const Interval(0.62, 1.0, curve: Curves.easeOut));

    _minTimer = Timer(const Duration(milliseconds: 2200), () {
      _minElapsed = true;
      _tryFinish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheStarted) return;
    _precacheStarted = true;
    precacheImage(const AssetImage('assets/images/app_icon.png'), context);
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    _intro.dispose();
    _idle.dispose();
    _exit.dispose();
    super.dispose();
  }

  void _tryFinish() {
    if (_closing || !mounted) return;
    if (!_minElapsed) return;
    if (!context.read<AppController>().ready) return;
    _closing = true;
    _exit.forward().whenComplete(() {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    if (app.ready) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryFinish());
    }
    final s = S(app.language);
    final v = app.visuals;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: v.bgTop,
      ),
      child: Scaffold(
        backgroundColor: v.bgTop,
        body: AnimatedBuilder(
          animation: Listenable.merge([_intro, _idle, _exit]),
          builder: (context, _) {
            final exitT = Curves.easeInCubic.transform(_exit.value);
            return Opacity(
              opacity: 1 - exitT,
              child: Transform.scale(
                scale: 1 + exitT * 0.04,
                child: GameBackground(
                  visuals: v,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _iconBlock(v),
                                const SizedBox(height: 22),
                                Opacity(
                                  opacity: _title.value,
                                  child: Transform.translate(
                                    offset: Offset(0, 16 * (1 - _title.value)),
                                    child: Text(
                                      s.appName,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 34,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.6,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Opacity(
                                  opacity: _tagline.value,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(99),
                                          color: v.playCta.withValues(alpha: 0.95),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        s.tagline.toUpperCase(),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: v.accent.withValues(alpha: 0.95),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 3.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 18,
                            child: Opacity(
                              opacity: _loader.value,
                              child: _BottomLoader(
                                t: _idle.value,
                                color: v.playCta,
                                label: s.loading,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _iconBlock(GameVisuals v) {
    final pulse = 0.7 + 0.3 * (0.5 + 0.5 * sin(_idle.value * pi * 2));
    final float = sin(_idle.value * pi * 2) * 4;
    return Transform.translate(
      offset: Offset(0, float),
      child: SizedBox(
        width: 188,
        height: 188,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: v.playCta.withValues(alpha: 0.26 * _glow.value * pulse),
                    blurRadius: 40,
                    spreadRadius: 6,
                  ),
                  BoxShadow(
                    color: v.accent.withValues(alpha: 0.18 * _glow.value),
                    blurRadius: 22,
                  ),
                ],
              ),
            ),
            const Image(
              image: AssetImage('assets/images/app_icon.png'),
              width: 168,
              height: 168,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomLoader extends StatelessWidget {
  const _BottomLoader({required this.t, required this.color, required this.label});

  final double t;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 132,
          height: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: Stack(
              children: [
                ColoredBox(color: Colors.white.withValues(alpha: 0.14)),
                Align(
                  alignment: Alignment(-1.4 + 2.8 * t, 0),
                  child: FractionallySizedBox(
                    widthFactor: 0.38,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        gradient: LinearGradient(
                          colors: [
                            color.withValues(alpha: 0.15),
                            color,
                            Colors.white.withValues(alpha: 0.9),
                            color,
                            color.withValues(alpha: 0.15),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.8,
          ),
        ),
      ],
    );
  }
}
