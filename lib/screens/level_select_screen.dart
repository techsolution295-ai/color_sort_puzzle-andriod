import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/catalog.dart';
import '../game/engine.dart';
import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../widgets/ui_kit.dart';
import 'gameplay_screen.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = S(app.language);
    final v = app.visuals;
    final pct = app.completedCount / LevelCatalog.totalLevels;

    return Directionality(
      textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: GameBackground(
          visuals: v,
          child: SafeArea(
            child: Column(
              children: [
                FadeSlideIn(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 20, 0),
                    child: Row(
                      children: [
                        CircleIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(s.selectLevel, style: kTitle(20))),
                        CoinBadge(coins: app.coins),
                      ],
                    ),
                  ),
                ),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(s.progress, style: kBody(13, color: Colors.white54)),
                            const Spacer(),
                            Text('${(pct * 100).toStringAsFixed(0)}%', style: kTitle(14, color: v.playCta)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ProgressBar(value: pct, color: v.playCta),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: 10,
                    itemBuilder: (context, section) {
                      final start = section * 50 + 1;
                      final end = start + 49;
                      final tier = s.tier(LevelCatalog.tierName(start));
                      return FadeSlideIn(
                        delay: Duration(milliseconds: 90 * (section.clamp(0, 5))),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: GlassCard(
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(tier.toUpperCase(), style: kBody(11, color: v.accent, weight: FontWeight.w800)),
                                    const Spacer(),
                                    Text('$start–$end', style: kBody(12, color: Colors.white38)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: 50,
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 5,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 10,
                                    childAspectRatio: 0.78,
                                  ),
                                  itemBuilder: (_, i) {
                                    final level = start + i;
                                    final dot = _LevelDot(
                                      level: level,
                                      locked: level > app.highestUnlocked,
                                      current: level == app.currentLevel,
                                      stars: app.stars[level - 1],
                                      special: LevelCatalog.specFor(level).special,
                                      accent: v.playCta,
                                      onTap: () {
                                        app.click();
                                        Navigator.push(
                                          context,
                                          fadeRoute(GameplayScreen(
                                            args: GameplayArgs(mode: PlayMode.classic, level: level),
                                          )),
                                        );
                                      },
                                    );
                                    if (section > 0) return dot;
                                    return TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: 1),
                                      duration: Duration(milliseconds: 260 + (i % 10) * 32),
                                      curve: Curves.easeOutBack,
                                      builder: (_, t, child) => Opacity(
                                        opacity: t.clamp(0.0, 1.0),
                                        child: Transform.scale(scale: 0.78 + 0.22 * t.clamp(0.0, 1.0), child: child),
                                      ),
                                      child: dot,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelDot extends StatelessWidget {
  const _LevelDot({
    required this.level,
    required this.locked,
    required this.current,
    required this.stars,
    required this.special,
    required this.accent,
    required this.onTap,
  });

  final int level;
  final bool locked;
  final bool current;
  final int stars;
  final SpecialKind? special;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dot = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: locked
            ? null
            : current
                ? LinearGradient(colors: [Color.lerp(accent, Colors.white, 0.25)!, accent])
                : stars > 0
                    ? LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.16),
                          Colors.white.withValues(alpha: 0.08),
                        ],
                      )
                    : null,
        color: locked ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.08),
        border: Border.all(
          color: current
              ? accent
              : special != null && !locked
                  ? accent.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.12),
          width: current ? 2 : 1,
        ),
        boxShadow: current ? [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 10)] : null,
      ),
      child: locked
          ? const Icon(Icons.lock_rounded, size: 16, color: Colors.white30)
          : Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$level',
                  style: kTitle(
                    13,
                    color: current ? const Color(0xFF1A1200) : Colors.white,
                    weight: FontWeight.w700,
                  ),
                ),
                if (special != null)
                  const Positioned(
                    top: 2,
                    right: 4,
                    child: Icon(Icons.auto_awesome_rounded, size: 8, color: Color(0xFFFFD54F)),
                  ),
              ],
            ),
    );

    final body = Column(
      children: [
        current ? Pulse(child: dot) : dot,
        const SizedBox(height: 4),
        if (!locked)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Icon(
                  Icons.star_rounded,
                  size: 8,
                  color: i < stars ? const Color(0xFFFFD54F) : Colors.white24,
                ),
            ],
          )
        else
          const SizedBox(height: 8),
      ],
    );

    if (locked) return body;
    return PressScale(onTap: onTap, child: body);
  }
}
