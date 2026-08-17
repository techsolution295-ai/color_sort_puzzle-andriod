import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/catalog.dart';
import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../theme/visuals.dart';
import '../widgets/glass_tube.dart';
import '../widgets/ui_kit.dart';
import 'achievements_screen.dart';
import 'gameplay_screen.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';
import 'themes_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = S(app.language);
    final v = app.visuals;
    final pct = (app.completedCount / LevelCatalog.totalLevels).clamp(0.0, 1.0);

    return Directionality(
      textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: GameBackground(
          visuals: v,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.settings_rounded,
                        onTap: () => Navigator.push(context, fadeRoute(const SettingsScreen())),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: app.canClaimReward
                            ? Pulse(
                                child: CircleIconButton(
                                  icon: Icons.card_giftcard_rounded,
                                  highlight: true,
                                  onTap: () => _reward(context, app, s, v),
                                ),
                              )
                            : CircleIconButton(
                                icon: Icons.card_giftcard_rounded,
                                onTap: () => _reward(context, app, s, v),
                              ),
                      ),
                      CoinBadge(coins: app.coins),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        FadeSlideIn(
                          child: Text(s.tagline.toUpperCase(), style: kBody(12, color: v.accent, weight: FontWeight.w800)),
                        ),
                        const SizedBox(height: 6),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 80),
                          child: Text(s.appName, textAlign: TextAlign.center, style: kTitle(34)),
                        ),
                        const SizedBox(height: 24),
                        const FadeSlideIn(
                          delay: Duration(milliseconds: 140),
                          child: FloatY(child: _HeroTubes()),
                        ),
                        const SizedBox(height: 32),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 220),
                          child: GlowButton(
                            label: s.play,
                            color: v.playCta,
                            big: true,
                            expand: true,
                            icon: Icons.play_arrow_rounded,
                            onTap: () {
                              app.click();
                              Navigator.push(
                                context,
                                fadeRoute(GameplayScreen(
                                  args: GameplayArgs(mode: PlayMode.classic, level: app.currentLevel),
                                )),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 280),
                          child: Column(
                            children: [
                              Text(
                                '${s.level} ${app.currentLevel}  ·  ${LevelCatalog.totalLevels}',
                                style: kBody(13, color: Colors.white54),
                              ),
                              const SizedBox(height: 8),
                              ProgressBar(value: pct, color: v.playCta),
                              const SizedBox(height: 6),
                              Text(
                                '${(pct * 100).toStringAsFixed(0)}% ${s.progress.toLowerCase()}',
                                style: kBody(12, color: Colors.white38),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 340),
                          child: Row(
                            children: [
                              Expanded(
                                child: _ModeCard(
                                  icon: Icons.grid_view_rounded,
                                  label: s.levels,
                                  onTap: () {
                                    app.click();
                                    Navigator.push(context, fadeRoute(const LevelSelectScreen()));
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ModeCard(
                                  icon: Icons.wb_sunny_rounded,
                                  label: s.daily,
                                  onTap: () {
                                    app.click();
                                    _daily(context, app, s, v);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 400),
                          child: Row(
                            children: [
                              Expanded(
                                child: _ModeCard(
                                  icon: Icons.palette_outlined,
                                  label: s.themes,
                                  onTap: () {
                                    app.click();
                                    Navigator.push(context, fadeRoute(const ThemesScreen()));
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _ModeCard(
                                  icon: Icons.emoji_events_outlined,
                                  label: s.achievements,
                                  onTap: () {
                                    app.click();
                                    Navigator.push(context, fadeRoute(const AchievementsScreen()));
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: FadeSlideIn(
                    delay: const Duration(milliseconds: 480),
                    child: Row(
                      children: [
                        Expanded(
                          child: _DockTile(
                            icon: Icons.timer_outlined,
                            label: s.timeChallenge,
                            onTap: () {
                              app.click();
                              Navigator.push(context, fadeRoute(const GameplayScreen(args: GameplayArgs(mode: PlayMode.timeAttack))));
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DockTile(
                            icon: Icons.all_inclusive_rounded,
                            label: s.endless,
                            onTap: () {
                              app.click();
                              Navigator.push(context, fadeRoute(const GameplayScreen(args: GameplayArgs(mode: PlayMode.endless))));
                            },
                          ),
                        ),
                      ],
                    ),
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

class _HeroTubes extends StatelessWidget {
  const _HeroTubes();

  @override
  Widget build(BuildContext context) {
    final v = context.watch<AppController>().visuals;
    return SizedBox(
      height: 168,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          GlassTube(
            balls: const [0, 1, 2, 0],
            capacity: 4,
            visuals: v,
            selected: false,
            hinted: false,
            showPattern: false,
            premiumBalls: false,
            width: 52,
            height: 156,
          ),
          const SizedBox(width: 18),
          GlassTube(
            balls: const [1, 1, 1, 1],
            capacity: 4,
            visuals: v,
            selected: true,
            hinted: false,
            showPattern: false,
            premiumBalls: false,
            width: 56,
            height: 168,
          ),
          const SizedBox(width: 18),
          GlassTube(
            balls: const [2, 0, 2],
            capacity: 4,
            visuals: v,
            selected: false,
            hinted: false,
            showPattern: false,
            premiumBalls: false,
            width: 52,
            height: 156,
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 26),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, style: kBody(13, color: Colors.white, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _DockTile extends StatelessWidget {
  const _DockTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      radius: 18,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: kBody(13, color: Colors.white, weight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

void _daily(BuildContext context, AppController app, S s, GameVisuals v) {
  final left = app.premium ? 99 : (3 - app.dailyAttempts).clamp(0, 3);
  showAppPopup<void>(
    context: context,
    visuals: v,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFFD54F), size: 42),
        const SizedBox(height: 10),
        Text(s.daily, style: kTitle(24)),
        const SizedBox(height: 8),
        Text('${s.attempts}: $left   ·   ${s.streak}: ${app.streak}', style: kBody(14)),
        const SizedBox(height: 20),
        GlowButton(
          label: s.start,
          color: v.playCta,
          expand: true,
          onTap: () {
            Navigator.pop(context);
            if (!app.consumeDailyAttempt()) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.oneAttempt)));
              return;
            }
            Navigator.push(context, fadeRoute(const GameplayScreen(args: GameplayArgs(mode: PlayMode.daily))));
          },
        ),
      ],
    ),
  );
}

void _reward(BuildContext context, AppController app, S s, GameVisuals v) {
  showAppPopup<void>(
    context: context,
    visuals: v,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.card_giftcard_rounded, color: Color(0xFFFFD54F), size: 42),
        const SizedBox(height: 8),
        Text(s.dailyReward, style: kTitle(24)),
        const SizedBox(height: 4),
        Text('${s.streak}: ${app.streak}', style: kBody(14)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < 7; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: 78,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: i == app.rewardIndex && app.canClaimReward
                      ? v.playCta.withValues(alpha: 0.28)
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: i == app.rewardIndex ? v.playCta.withValues(alpha: 0.7) : Colors.white12,
                  ),
                ),
                child: Column(
                  children: [
                    Text('${s.day} ${i + 1}', style: kBody(11, color: Colors.white54)),
                    const SizedBox(height: 4),
                    Text(
                      i == 2
                          ? s.hint
                          : i == 4
                              ? s.extraTube
                              : i == 6
                                  ? '300+'
                                  : '${app.rewardForDay(i)}',
                      style: kBody(12, color: Colors.white, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        GlowButton(
          label: app.canClaimReward ? s.claim : s.claimed,
          color: v.playCta,
          expand: true,
          onTap: app.canClaimReward
              ? () {
                  app.claimDailyReward();
                  Navigator.pop(context);
                }
              : () => Navigator.pop(context),
        ),
      ],
    ),
  );
}

// void _premium(BuildContext context, AppController app, S s, GameVisuals v) {
//   showAppPopup<void>(
//     context: context,
//     visuals: v,
//     child: Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD54F), size: 42),
//         const SizedBox(height: 10),
//         Text(s.premium, style: kTitle(24)),
//         GlowButton(
//           label: s.buyPremium,
//           color: v.playCta,
//           expand: true,
//           onTap: () {
//             app.activatePremium();
//             Navigator.pop(context);
//           },
//         ),
//       ],
//     ),
//   );
// }
