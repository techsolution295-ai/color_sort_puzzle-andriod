import 'dart:math';

import 'engine.dart';

class LevelCatalog {
  static const int totalLevels = 500;

  static LevelSpec specFor(int id) {
    assert(id >= 1 && id <= totalLevels);
    final special = _special(id);
    late int colors;
    late int empty;
    late int mix;

    if (id <= 20) {
      colors = id <= 8 ? 2 : 3;
      empty = id <= 5 ? 2 : (id % 2 == 0 ? 2 : 1);
      mix = 4 + id;
    } else if (id <= 50) {
      colors = id <= 35 ? 3 : 4;
      empty = 2;
      mix = 16 + ((id - 21) * 0.6).round();
    } else if (id <= 100) {
      colors = id <= 75 ? 4 : 5;
      empty = 2;
      mix = 28 + ((id - 51) * 0.35).round();
    } else if (id <= 200) {
      colors = id <= 150 ? 5 : 6;
      empty = 2;
      mix = 40 + ((id - 101) * 0.2).round();
    } else if (id <= 300) {
      colors = id <= 250 ? 6 : 7;
      empty = id % 17 == 0 ? 1 : 2;
      mix = 55 + ((id - 201) * 0.18).round();
    } else if (id <= 400) {
      colors = id <= 350 ? 7 : 8;
      empty = id % 13 == 0 ? 1 : 2;
      mix = 72 + ((id - 301) * 0.16).round();
    } else {
      colors = id <= 440
          ? 8
          : id <= 470
              ? 9
              : 10;
      empty = id % 11 == 0 ? 1 : 2;
      mix = 88 + ((id - 401) * 0.22).round();
    }

    if (special == SpecialKind.bonus) {
      empty = (empty + 1).clamp(1, 3);
      mix = max(4, mix - 8);
    } else if (special == SpecialKind.challenge || special == SpecialKind.boss) {
      empty = max(1, empty - (special == SpecialKind.boss ? 1 : 0));
      if (special == SpecialKind.boss) {
        colors = (colors + 1).clamp(2, 10);
        empty = empty == 0 ? 1 : empty;
        if (colors + empty < 3) empty = 2;
      }
      mix += special == SpecialKind.boss ? 12 : 6;
    }

    empty = empty.clamp(1, 3);
    colors = colors.clamp(2, 10);

    return LevelSpec(
      id: id,
      colors: colors,
      emptyTubes: empty,
      capacity: 4,
      mixSteps: mix,
      special: special,
    );
  }

  static SpecialKind? _special(int id) {
    if (id % 100 == 0) return SpecialKind.boss;
    if (id % 50 == 0) return SpecialKind.challenge;
    if (id % 25 == 0) {
      return id % 75 == 0 ? SpecialKind.bonusCoins : SpecialKind.bonus;
    }
    return null;
  }

  static String tierName(int id) {
    if (id <= 20) return 'beginner';
    if (id <= 50) return 'easy';
    if (id <= 100) return 'normal';
    if (id <= 200) return 'medium';
    if (id <= 300) return 'hard';
    if (id <= 400) return 'veryHard';
    return 'expert';
  }

  static GeneratedLevel build(int id) {
    final spec = specFor(id);
    return PuzzleGenerator(id * 99991 + 17).generate(spec);
  }

  static GeneratedLevel dailyFor(DateTime day) {
    final key = day.year * 10000 + day.month * 100 + day.day;
    final spec = LevelSpec(
      id: key,
      colors: 5 + (key % 3),
      emptyTubes: 2,
      capacity: 4,
      mixSteps: 42 + (key % 20),
    );
    return PuzzleGenerator(key * 13 + 2026).generate(spec);
  }

  static GeneratedLevel timeChallenge(int seed) {
    final spec = LevelSpec(
      id: seed,
      colors: 4 + (seed % 3),
      emptyTubes: 2,
      capacity: 4,
      mixSteps: 28 + (seed % 18),
    );
    return PuzzleGenerator(seed).generate(spec);
  }

  static GeneratedLevel endless(int round) {
    final colors = (3 + round ~/ 2).clamp(3, 10);
    final spec = LevelSpec(
      id: round,
      colors: colors,
      emptyTubes: round > 8 && round % 4 == 0 ? 1 : 2,
      capacity: 4,
      mixSteps: 12 + round * 4,
    );
    return PuzzleGenerator(9000 + round * 131).generate(spec);
  }
}
