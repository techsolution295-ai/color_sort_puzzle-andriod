import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../widgets/ui_kit.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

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
                FadeSlideIn(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: Row(
                      children: [
                        CircleIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 12),
                        Text(s.achievements, style: kTitle(22)),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    itemCount: achievementsCatalog.length,
                    itemBuilder: (_, i) {
                      final a = achievementsCatalog[i];
                      final got = app.unlockedAchievements.contains(a.id);
                      return FadeSlideIn(
                        delay: Duration(milliseconds: 40 * i.clamp(0, 8)),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GlassCard(
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: (got ? v.playCta : Colors.white).withValues(alpha: got ? 0.22 : 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    got ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
                                    color: got ? v.playCta : Colors.white38,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    s.ur ? a.ur : a.en,
                                    style: kBody(15, color: Colors.white, weight: FontWeight.w800),
                                  ),
                                ),
                                Text('+${a.coins}', style: kTitle(14, color: const Color(0xFFFFD54F))),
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
