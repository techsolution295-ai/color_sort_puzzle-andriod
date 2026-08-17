import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../audio/music_catalog.dart';
import '../l10n/strings.dart';
import '../legal/legal.dart';
import '../state/app_controller.dart';
import '../theme/visuals.dart';
import '../widgets/ui_kit.dart';
import 'music_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                FadeSlideIn(
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.settingsTitle, style: kTitle(24)),
                          Text(s.appName, style: kBody(12, color: Colors.white54)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: GlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: v.playCta.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.tune_rounded, color: v.playCta, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.appName, style: kTitle(16)),
                              const SizedBox(height: 4),
                              Text(s.tagline, style: kBody(12, color: Colors.white54)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 130),
                  child: _Group(
                    title: s.sound,
                    children: [
                      _SwitchRow(
                        icon: Icons.volume_up_rounded,
                        label: s.sound,
                        value: app.sound,
                        accent: v.playCta,
                        onChanged: () => app.toggle('sound'),
                      ),
                      _SwitchRow(
                        icon: Icons.music_note_rounded,
                        label: s.music,
                        value: app.music,
                        accent: v.playCta,
                        onChanged: () => app.toggle('music'),
                      ),
                      _SwitchRow(
                        icon: Icons.vibration_rounded,
                        label: s.vibration,
                        value: app.vibration,
                        accent: v.playCta,
                        onChanged: () => app.toggle('vibration'),
                      ),
                      _NavRow(
                        icon: Icons.library_music_rounded,
                        label: s.soundtrack,
                        value: MusicCatalog.byId(app.musicTrackId).title(s.ur),
                        onTap: () {
                          app.click();
                          Navigator.push(context, fadeRoute(const MusicScreen()));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 180),
                  child: _Group(
                    title: s.preferences,
                    children: [
                      _SwitchRow(
                        icon: Icons.notifications_none_rounded,
                        label: s.notifications,
                        value: app.notifications,
                        accent: v.playCta,
                        onChanged: () => app.toggle('notifications'),
                      ),
                      _SwitchRow(
                        icon: Icons.texture_rounded,
                        label: s.patterns,
                        value: app.patterns,
                        accent: v.playCta,
                        onChanged: () => app.toggle('patterns'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 230),
                  child: _Group(
                    title: s.language,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: _LangChip(
                                label: s.english,
                                selected: app.language == 'en',
                                accent: v.playCta,
                                onTap: () => app.setLanguage('en'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _LangChip(
                                label: s.urdu,
                                selected: app.language == 'ur',
                                accent: v.playCta,
                                onTap: () => app.setLanguage('ur'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 280),
                  child: _Group(
                    title: s.support,
                    children: [
                      _NavRow(
                        icon: Icons.privacy_tip_outlined,
                        label: s.privacy,
                        onTap: () => _openUrl(Legal.privacyPolicyUrl),
                      ),
                      _NavRow(
                        icon: Icons.description_outlined,
                        label: s.terms,
                        onTap: () => _openUrl(Legal.termsUrl),
                      ),
                      _NavRow(
                        icon: Icons.support_agent_rounded,
                        label: s.support,
                        onTap: () => _openUrl(Legal.supportEmailUri),
                      ),
                    ],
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

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(title.toUpperCase(), style: kBody(11, color: Colors.white54, weight: FontWeight.w800)),
        ),
        GlassCard(
          padding: EdgeInsets.zero,
          radius: 20,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: Colors.white.withValues(alpha: 0.06), indent: 16, endIndent: 16),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final Color accent;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: kBody(15, color: Colors.white, weight: FontWeight.w800))),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 28,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: value ? accent : Colors.white.withValues(alpha: 0.16),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: kTitle(14, color: selected ? const Color(0xFF1A1200) : Colors.white),
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.icon, required this.label, required this.onTap, this.value});
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: kBody(15, color: Colors.white, weight: FontWeight.w700))),
            if (value != null) ...[
              Flexible(
                child: Text(
                  value!,
                  overflow: TextOverflow.ellipsis,
                  style: kBody(12, color: Colors.white54),
                ),
              ),
              const SizedBox(width: 4),
            ],
            const Icon(Icons.chevron_right_rounded, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}

Future<void> _openUrl(String url) async {
  final uri = Uri.parse(url);
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
