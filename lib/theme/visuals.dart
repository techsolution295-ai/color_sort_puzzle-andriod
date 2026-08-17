import 'package:flutter/material.dart';

enum BallHue {
  red,
  blue,
  green,
  yellow,
  purple,
  orange,
  pink,
  cyan,
  lime,
  magenta,
}

enum ThemeId {
  classicPurple,
  oceanBlue,
  candy,
  sunset,
  neon,
  galaxy,
  forest,
  fire,
  gold,
  crystal,
}

class BallLook {
  const BallLook(this.color, {this.symbol = '●'});
  final Color color;
  final String symbol;
}

class GameVisuals {
  const GameVisuals({
    required this.id,
    required this.nameEn,
    required this.nameUr,
    required this.free,
    required this.bgTop,
    required this.bgBottom,
    required this.accent,
    required this.accent2,
    required this.panel,
    required this.tubeGlass,
    required this.tubeRim,
    required this.playCta,
  });

  final ThemeId id;
  final String nameEn;
  final String nameUr;
  final bool free;
  final Color bgTop;
  final Color bgBottom;
  final Color accent;
  final Color accent2;
  final Color panel;
  final Color tubeGlass;
  final Color tubeRim;
  final Color playCta;

  String name(bool ur) => ur ? nameUr : nameEn;

  static const balls = <BallLook>[
    BallLook(Color(0xFFFF3B4A), symbol: '●'),
    BallLook(Color(0xFF2F86FF), symbol: '■'),
    BallLook(Color(0xFF2ECC71), symbol: '▲'),
    BallLook(Color(0xFFFFD21F), symbol: '★'),
    BallLook(Color(0xFFA855F7), symbol: '◆'),
    BallLook(Color(0xFFFF8A1F), symbol: '✚'),
    BallLook(Color(0xFFFF4F9A), symbol: '♥'),
    BallLook(Color(0xFF00D4E0), symbol: '✦'),
    BallLook(Color(0xFFC6E000), symbol: '◆'),
    BallLook(Color(0xFFE11D74), symbol: '●'),
  ];

  static BallLook ball(int colorIndex) => balls[colorIndex % balls.length];

  static const all = <GameVisuals>[
    GameVisuals(
      id: ThemeId.classicPurple,
      nameEn: 'Classic Purple',
      nameUr: 'کلاسیک پرپل',
      free: true,
      bgTop: Color(0xFF0F0B1C),
      bgBottom: Color(0xFF2A1854),
      accent: Color(0xFFD4B8F0),
      accent2: Color(0xFFB39DDB),
      panel: Color(0x332A1254),
      tubeGlass: Color(0x66FFFFFF),
      tubeRim: Color(0x99EDE7F6),
      playCta: Color(0xFFFFD54F),
    ),
    GameVisuals(
      id: ThemeId.oceanBlue,
      nameEn: 'Ocean Blue',
      nameUr: 'اوشین بلیو',
      free: true,
      bgTop: Color(0xFF001233),
      bgBottom: Color(0xFF0077B6),
      accent: Color(0xFF90E0EF),
      accent2: Color(0xFF48CAE4),
      panel: Color(0xCC023E8A),
      tubeGlass: Color(0x66E0F7FA),
      tubeRim: Color(0xCCB2EBF2),
      playCta: Color(0xFFFFD166),
    ),
    GameVisuals(
      id: ThemeId.candy,
      nameEn: 'Candy',
      nameUr: 'کینڈی',
      free: true,
      bgTop: Color(0xFF4A1942),
      bgBottom: Color(0xFFFF8FAB),
      accent: Color(0xFFFFC2D1),
      accent2: Color(0xFFFFAFCC),
      panel: Color(0xCC6D214F),
      tubeGlass: Color(0x66FFFFFF),
      tubeRim: Color(0xCCFFC2D1),
      playCta: Color(0xFFFFE066),
    ),
    GameVisuals(
      id: ThemeId.sunset,
      nameEn: 'Sunset',
      nameUr: 'سن سیٹ',
      free: true,
      bgTop: Color(0xFF2B061E),
      bgBottom: Color(0xFFE85D04),
      accent: Color(0xFFFFBA08),
      accent2: Color(0xFFF48C06),
      panel: Color(0xCC6A040F),
      tubeGlass: Color(0x66FFE8D6),
      tubeRim: Color(0xCCFFD166),
      playCta: Color(0xFFFFE066),
    ),
    GameVisuals(
      id: ThemeId.neon,
      nameEn: 'Neon',
      nameUr: 'نیون',
      free: true,
      bgTop: Color(0xFF050505),
      bgBottom: Color(0xFF1A0033),
      accent: Color(0xFFFF2BD6),
      accent2: Color(0xFF00F5FF),
      panel: Color(0xCC120018),
      tubeGlass: Color(0x6600F5FF),
      tubeRim: Color(0xCCFF2BD6),
      playCta: Color(0xFF00F5FF),
    ),
    GameVisuals(
      id: ThemeId.galaxy,
      nameEn: 'Galaxy',
      nameUr: 'گیلیکسی',
      free: true,
      bgTop: Color(0xFF050016),
      bgBottom: Color(0xFF3A0CA3),
      accent: Color(0xFFC77DFF),
      accent2: Color(0xFF7B2CBF),
      panel: Color(0xCC240046),
      tubeGlass: Color(0x66E0AAFF),
      tubeRim: Color(0xCCC77DFF),
      playCta: Color(0xFFFFD60A),
    ),
    GameVisuals(
      id: ThemeId.forest,
      nameEn: 'Forest',
      nameUr: 'جنگل',
      free: true,
      bgTop: Color(0xFF081C15),
      bgBottom: Color(0xFF2D6A4F),
      accent: Color(0xFF95D5B2),
      accent2: Color(0xFF52B788),
      panel: Color(0xCC1B4332),
      tubeGlass: Color(0x66D8F3DC),
      tubeRim: Color(0xCC95D5B2),
      playCta: Color(0xFFFFDD00),
    ),
    GameVisuals(
      id: ThemeId.fire,
      nameEn: 'Fire',
      nameUr: 'آگ',
      free: true,
      bgTop: Color(0xFF1A0000),
      bgBottom: Color(0xFF9B2226),
      accent: Color(0xFFFF6B35),
      accent2: Color(0xFFF48C06),
      panel: Color(0xCC370617),
      tubeGlass: Color(0x66FFB703),
      tubeRim: Color(0xCCFF6B35),
      playCta: Color(0xFFFFD166),
    ),
    GameVisuals(
      id: ThemeId.gold,
      nameEn: 'Gold',
      nameUr: 'گولڈ',
      free: true,
      bgTop: Color(0xFF1A1408),
      bgBottom: Color(0xFF7A5C12),
      accent: Color(0xFFFFE08A),
      accent2: Color(0xFFE6B325),
      panel: Color(0xCC3D2B0B),
      tubeGlass: Color(0x66FFF3C4),
      tubeRim: Color(0xCCFFD166),
      playCta: Color(0xFFFFE08A),
    ),
    GameVisuals(
      id: ThemeId.crystal,
      nameEn: 'Crystal',
      nameUr: 'کرسٹل',
      free: true,
      bgTop: Color(0xFF0B1D26),
      bgBottom: Color(0xFF4CC9F0),
      accent: Color(0xFFE0FBFC),
      accent2: Color(0xFF98C1D9),
      panel: Color(0xCC1B3A4B),
      tubeGlass: Color(0x99FFFFFF),
      tubeRim: Color(0xCCE0FBFC),
      playCta: Color(0xFFFFE066),
    ),
  ];

  static GameVisuals of(ThemeId id) => all.firstWhere((t) => t.id == id);
}
