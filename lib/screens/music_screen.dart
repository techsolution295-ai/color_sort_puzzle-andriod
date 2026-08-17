import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../audio/music_catalog.dart';
import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../widgets/ui_kit.dart';

class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = S(app.language);
    final v = app.visuals;
    final current = MusicCatalog.byId(app.musicTrackId);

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
                        Expanded(child: Text(s.soundtrack, style: kTitle(22))),
                      ],
                    ),
                  ),
                ),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: GlassCard(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Row(
                        children: [
                          _Art(color: current.color, icon: current.icon, playing: app.music, big: true),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  app.music ? s.nowPlaying : s.musicOff,
                                  style: kBody(11, color: Colors.white54, weight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(current.title(s.ur), style: kTitle(18)),
                                const SizedBox(height: 2),
                                Text(current.composer(s.ur), style: kBody(12, color: Colors.white70)),
                              ],
                            ),
                          ),
                          PressScale(
                            onTap: () => app.toggle('music'),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: app.music ? v.playCta : Colors.white.withValues(alpha: 0.12),
                              ),
                              child: Icon(
                                app.music ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: app.music ? const Color(0xFF1A1200) : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: MusicCatalog.tracks.length,
                    itemBuilder: (context, i) {
                      final track = MusicCatalog.tracks[i];
                      final selected = track.id == app.musicTrackId;
                      return FadeSlideIn(
                        delay: Duration(milliseconds: 60 + i * 40),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: PressScale(
                            onTap: () {
                              app.click();
                              app.setMusicTrack(track.id);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? track.color.withValues(alpha: 0.22)
                                    : Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected
                                      ? track.color.withValues(alpha: 0.75)
                                      : Colors.white.withValues(alpha: 0.12),
                                  width: selected ? 1.6 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  _Art(color: track.color, icon: track.icon, playing: selected && app.music),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(track.title(s.ur), style: kTitle(15)),
                                        const SizedBox(height: 2),
                                        Text(track.composer(s.ur), style: kBody(12, color: Colors.white60)),
                                      ],
                                    ),
                                  ),
                                  if (selected)
                                    Icon(Icons.check_circle_rounded, color: track.color)
                                  else
                                    Icon(Icons.play_circle_outline_rounded, color: Colors.white.withValues(alpha: 0.45)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Text(
                    s.musicCredit,
                    textAlign: TextAlign.center,
                    style: kBody(11, color: Colors.white38),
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

class _Art extends StatelessWidget {
  const _Art({
    required this.color,
    required this.icon,
    required this.playing,
    this.big = false,
  });

  final Color color;
  final IconData icon;
  final bool playing;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final size = big ? 58.0 : 46.0;
    final child = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.35)!],
        ),
        borderRadius: BorderRadius.circular(big ? 16 : 14),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: big ? 28 : 22),
    );
    return playing ? Pulse(child: child) : child;
  }
}
