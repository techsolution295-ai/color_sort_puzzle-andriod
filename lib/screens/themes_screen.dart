import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../theme/theme_backdrop.dart';
import '../theme/visuals.dart';
import '../widgets/ui_kit.dart';

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = S(app.language);
    final v = app.visuals;

    return Directionality(
      textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: GameBackground(
          visuals: v,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Text(s.themes, style: kTitle(22)),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: GameVisuals.all.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (_, i) {
                      final t = GameVisuals.all[i];
                      final open = app.themeUnlocked(t.id);
                      final selected = app.themeId == t.id;
                      return PressScale(
                        onTap: () async {
                          app.click();
                          if (open) {
                            app.selectTheme(t.id);
                            if (context.mounted) Navigator.pop(context);
                            return;
                          }
                          final buy = await showAppPopup<bool>(
                            context: context,
                            visuals: v,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(t.name(s.ur), style: kTitle(22)),
                                const SizedBox(height: 8),
                                Text('200 ${s.coins}', style: kBody(15)),
                                const SizedBox(height: 18),
                                GlowButton(
                                  label: s.claim,
                                  color: v.playCta,
                                  expand: true,
                                  onTap: () => Navigator.pop(context, true),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: Text(s.home, style: kBody(14, color: Colors.white54)),
                                ),
                              ],
                            ),
                          );
                          if (buy == true) {
                            if (app.spend(200)) {
                              app.unlockTheme(t.id);
                              app.selectTheme(t.id);
                              if (context.mounted) Navigator.pop(context);
                            } else if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.notEnough)));
                            }
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: selected ? t.playCta : Colors.white24,
                              width: selected ? 2.5 : 1,
                            ),
                            boxShadow: selected
                                ? [BoxShadow(color: t.playCta.withValues(alpha: 0.35), blurRadius: 16)]
                                : null,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(21),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [t.bgTop, t.bgBottom],
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned.fill(child: ThemeBackdrop(visuals: t, t: 0.45, compact: true)),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(t.name(s.ur), style: kTitle(17)),
                                      const Spacer(),
                                      Row(
                                        children: [
                                          _swatch(t.bgBottom),
                                          _swatch(t.accent),
                                          _swatch(t.accent2),
                                          _swatch(t.playCta),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        s.unlocked,
                                        style: kBody(12, color: Colors.white70, weight: FontWeight.w800),
                                      ),
                                    ],
                                  ),
                                ),
                                // if (!open)
                                //   Positioned.fill(
                                //     child: ColoredBox(
                                //       color: Colors.black.withValues(alpha: 0.28),
                                //       child: const Center(
                                //         child: Icon(Icons.lock_rounded, color: Colors.white70),
                                //       ),
                                //     ),
                                //   ),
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

  Widget _swatch(Color c) {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(right: 6),
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white54),
      ),
    );
  }
}
