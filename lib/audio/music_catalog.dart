import 'package:flutter/material.dart';

class MusicTrack {
  const MusicTrack({
    required this.id,
    required this.asset,
    required this.en,
    required this.ur,
    required this.composerEn,
    required this.composerUr,
    required this.color,
    required this.icon,
  });

  final String id;
  final String asset;
  final String en;
  final String ur;
  final String composerEn;
  final String composerUr;
  final Color color;
  final IconData icon;

  String title(bool urdu) => urdu ? ur : en;
  String composer(bool urdu) => urdu ? composerUr : composerEn;
}

class MusicCatalog {
  static const tracks = <MusicTrack>[
    MusicTrack(
      id: 'moonlight',
      asset: 'assets/audio/moonlight.mp3',
      en: 'Moonlight Sonata',
      ur: 'چاندنی سوناٹا',
      composerEn: 'Beethoven · Adagio',
      composerUr: 'بیٹہوفن · آداجیو',
      color: Color(0xFF7EB6FF),
      icon: Icons.nights_stay_rounded,
    ),
    MusicTrack(
      id: 'gymnopedie',
      asset: 'assets/audio/gymnopedie.mp3',
      en: 'Gymnopédie No. 1',
      ur: 'جم نوپیڈی نمبر 1',
      composerEn: 'Erik Satie · Piano',
      composerUr: 'ایرک ساٹی · پیانو',
      color: Color(0xFFE8C4A8),
      icon: Icons.spa_rounded,
    ),
    MusicTrack(
      id: 'bach',
      asset: 'assets/audio/bach.mp3',
      en: 'Prelude in C',
      ur: 'پریلیوڈ سی میجر',
      composerEn: 'J.S. Bach · WTC I',
      composerUr: 'باخ · کلاسیکل پیانو',
      color: Color(0xFFFFD54F),
      icon: Icons.music_note_rounded,
    ),
    MusicTrack(
      id: 'nocturne',
      asset: 'assets/audio/nocturne.mp3',
      en: 'Nocturne Op. 9 No. 2',
      ur: 'نوکٹرن',
      composerEn: 'Chopin · E-flat major',
      composerUr: 'شوپن · رات کا پیانو',
      color: Color(0xFF80CBC4),
      icon: Icons.brightness_2_rounded,
    ),
    MusicTrack(
      id: 'clair',
      asset: 'assets/audio/clair.mp3',
      en: 'Clair de Lune',
      ur: 'کلیر د لون',
      composerEn: 'Debussy · Suite bergamasque',
      composerUr: 'ڈیبیوسی · چاندنی',
      color: Color(0xFF90CAF9),
      icon: Icons.water_rounded,
    ),
    MusicTrack(
      id: 'winter',
      asset: 'assets/audio/winter.mp3',
      en: 'Winter · Largo',
      ur: 'سرما · لارگو',
      composerEn: 'Vivaldi · Four Seasons',
      composerUr: 'ویوالڈی · چار موسم',
      color: Color(0xFFB0BEC5),
      icon: Icons.ac_unit_rounded,
    ),
  ];

  static const defaultId = 'moonlight';

  static MusicTrack byId(String id) {
    return tracks.firstWhere((t) => t.id == id, orElse: () => tracks.first);
  }
}
