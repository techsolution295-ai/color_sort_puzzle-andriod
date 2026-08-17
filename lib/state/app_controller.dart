import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio/music_catalog.dart';
import '../audio/music_service.dart';
import '../game/catalog.dart';
import '../game/engine.dart';
import '../theme/visuals.dart';

enum PlayMode { classic, daily, timeAttack, endless }

class AchievementDef {
  const AchievementDef(this.id, this.en, this.ur, this.coins);
  final String id;
  final String en;
  final String ur;
  final int coins;
}

const achievementsCatalog = <AchievementDef>[
  AchievementDef('first', 'First Level', 'پہلا لیول', 20),
  AchievementDef('l10', '10 Levels Completed', '10 لیول مکمل', 30),
  AchievementDef('l50', '50 Levels Completed', '50 لیول مکمل', 80),
  AchievementDef('l100', '100 Levels Completed', '100 لیول مکمل', 150),
  AchievementDef('l250', '250 Levels Completed', '250 لیول مکمل', 250),
  AchievementDef('l500', '500 Levels Completed', '500 لیول مکمل', 500),
  AchievementDef('p10', '10 Perfect Levels', '10 پرفیکٹ لیول', 40),
  AchievementDef('p50', '50 Perfect Levels', '50 پرفیکٹ لیول', 120),
  AchievementDef('daily_master', 'Daily Challenge Master', 'ڈیلی چیلنج ماسٹر', 80),
  AchievementDef('s7', '7-Day Streak', '7 دن کا سلسلہ', 70),
  AchievementDef('s30', '30-Day Streak', '30 دن کا سلسلہ', 200),
];

class AppController extends ChangeNotifier {
  AppController();

  late SharedPreferences _p;
  bool ready = false;

  String language = 'en';
  ThemeId themeId = ThemeId.oceanBlue;
  bool sound = true;
  bool music = true;
  String musicTrackId = MusicCatalog.defaultId;
  bool vibration = true;
  bool notifications = false;
  bool patterns = false;
  bool premium = false;

  int coins = 120;
  int hints = 3;
  int extraTubes = 1;
  int shuffles = 1;
  int autoSorts = 1;

  int currentLevel = 1;
  int highestUnlocked = 1;
  late List<int> stars;
  int completedCount = 0;
  int perfectCount = 0;
  int dailyWins = 0;

  int streak = 0;
  String lastRewardDay = '';
  int rewardIndex = 0;
  String lastDailyDay = '';
  int dailyAttempts = 0;

  Set<String> unlockedThemes = {
    ThemeId.classicPurple.name,
    ThemeId.oceanBlue.name,
    ThemeId.candy.name,
    ThemeId.sunset.name,
  };
  Set<String> unlockedAchievements = {};

  int levelsSinceAd = 0;
  String? lastToast;

  GameVisuals get visuals => GameVisuals.of(themeId);

  bool _hydrated = false;

  /// Fast path so the first Flutter frame already uses the saved theme.
  Future<void> hydrate() async {
    if (_hydrated) return;
    _p = await SharedPreferences.getInstance();
    language = _p.getString('language') ?? 'en';
    if (!(_p.getBool('themeV2') ?? false)) {
      themeId = ThemeId.oceanBlue;
      unawaited(_p.setBool('themeV2', true));
      unawaited(_p.setString('theme', ThemeId.oceanBlue.name));
    } else {
      themeId = ThemeId.values.firstWhere(
        (t) => t.name == (_p.getString('theme') ?? ThemeId.oceanBlue.name),
        orElse: () => ThemeId.oceanBlue,
      );
    }
    _hydrated = true;
    notifyListeners();
  }

  Future<void> load() async {
    await hydrate();
    sound = _p.getBool('sound') ?? true;
    music = _p.getBool('music') ?? true;
    musicTrackId = MusicCatalog.byId(_p.getString('musicTrackId') ?? MusicCatalog.defaultId).id;
    vibration = _p.getBool('vibration') ?? true;
    notifications = _p.getBool('notifications') ?? false;
    patterns = _p.getBool('patterns') ?? false;
    premium = _p.getBool('premium') ?? false;
    coins = _p.getInt('coins') ?? 120;
    hints = _p.getInt('hints') ?? 3;
    extraTubes = _p.getInt('extraTubes') ?? 1;
    shuffles = _p.getInt('shuffles') ?? 1;
    autoSorts = _p.getInt('autoSorts') ?? 1;
    currentLevel = _p.getInt('currentLevel') ?? 1;
    highestUnlocked = _p.getInt('highestUnlocked') ?? 1;
    completedCount = _p.getInt('completedCount') ?? 0;
    perfectCount = _p.getInt('perfectCount') ?? 0;
    dailyWins = _p.getInt('dailyWins') ?? 0;
    streak = _p.getInt('streak') ?? 0;
    lastRewardDay = _p.getString('lastRewardDay') ?? '';
    rewardIndex = _p.getInt('rewardIndex') ?? 0;
    lastDailyDay = _p.getString('lastDailyDay') ?? '';
    dailyAttempts = _p.getInt('dailyAttempts') ?? 0;
    levelsSinceAd = _p.getInt('levelsSinceAd') ?? 0;
    unlockedThemes = (_p.getStringList('unlockedThemes') ?? unlockedThemes.toList()).toSet();
    unlockedAchievements = (_p.getStringList('achievements') ?? []).toSet();
    final packed = _p.getString('stars') ?? '';
    stars = List<int>.filled(LevelCatalog.totalLevels, 0);
    for (var i = 0; i < min(packed.length, stars.length); i++) {
      stars[i] = int.tryParse(packed[i]) ?? 0;
    }
    _refreshDailyWindow();
    ready = true;
    notifyListeners();
    unawaited(MusicService.instance.init(enabled: music, trackId: musicTrackId));
  }

  String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  DateTime get todayDate {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  void _refreshDailyWindow() {
    final today = _today();
    if (lastDailyDay != today) {
      dailyAttempts = 0;
    }
  }

  bool get canClaimReward => lastRewardDay != _today();

  Future<void> _save() async {
    await _p.setString('language', language);
    await _p.setString('theme', themeId.name);
    await _p.setBool('sound', sound);
    await _p.setBool('music', music);
    await _p.setString('musicTrackId', musicTrackId);
    await _p.setBool('vibration', vibration);
    await _p.setBool('notifications', notifications);
    await _p.setBool('patterns', patterns);
    await _p.setBool('premium', premium);
    await _p.setInt('coins', coins);
    await _p.setInt('hints', hints);
    await _p.setInt('extraTubes', extraTubes);
    await _p.setInt('shuffles', shuffles);
    await _p.setInt('autoSorts', autoSorts);
    await _p.setInt('currentLevel', currentLevel);
    await _p.setInt('highestUnlocked', highestUnlocked);
    await _p.setInt('completedCount', completedCount);
    await _p.setInt('perfectCount', perfectCount);
    await _p.setInt('dailyWins', dailyWins);
    await _p.setInt('streak', streak);
    await _p.setString('lastRewardDay', lastRewardDay);
    await _p.setInt('rewardIndex', rewardIndex);
    await _p.setString('lastDailyDay', lastDailyDay);
    await _p.setInt('dailyAttempts', dailyAttempts);
    await _p.setInt('levelsSinceAd', levelsSinceAd);
    await _p.setStringList('unlockedThemes', unlockedThemes.toList());
    await _p.setStringList('achievements', unlockedAchievements.toList());
    await _p.setString('stars', stars.map((e) => e.toString()).join());
  }

  void click() {
    if (sound) SystemSound.play(SystemSoundType.click);
    if (vibration) HapticFeedback.selectionClick();
  }

  void thud() {
    if (sound) SystemSound.play(SystemSoundType.click);
    if (vibration) HapticFeedback.lightImpact();
  }

  void successHaptic() {
    if (vibration) HapticFeedback.mediumImpact();
  }

  void setLanguage(String code) {
    language = code;
    _save();
    notifyListeners();
  }

  void setMusicTrack(String id) {
    musicTrackId = MusicCatalog.byId(id).id;
    music = true;
    MusicService.instance.setTrack(musicTrackId);
    _save();
    notifyListeners();
  }

  void toggle(String key) {
    switch (key) {
      case 'sound':
        sound = !sound;
        break;
      case 'music':
        music = !music;
        MusicService.instance.setEnabled(music);
        break;
      case 'vibration':
        vibration = !vibration;
        break;
      case 'notifications':
        notifications = !notifications;
        break;
      case 'patterns':
        patterns = !patterns;
        break;
    }
    _save();
    notifyListeners();
  }

  bool themeUnlocked(ThemeId id) => true; // all themes free for now

  // bool themeUnlocked(ThemeId id) {
  //   final v = GameVisuals.of(id);
  //   if (v.free) return true;
  //   if (premium) return true;
  //   return unlockedThemes.contains(id.name);
  // }

  void selectTheme(ThemeId id) {
    if (!themeUnlocked(id)) return;
    themeId = id;
    _save();
    notifyListeners();
  }

  void unlockTheme(ThemeId id) {
    unlockedThemes.add(id.name);
    _save();
    notifyListeners();
  }

  bool spend(int amount) => true; // everything free for now

  // bool spend(int amount) {
  //   if (premium) return true;
  //   if (coins < amount) return false;
  //   coins -= amount;
  //   _save();
  //   notifyListeners();
  //   return true;
  // }

  void addCoins(int n) {
    coins += n;
    _save();
    notifyListeners();
  }

  void grantHint([int n = 1]) {
    hints += n;
    _save();
    notifyListeners();
  }

  bool consumeHint() => true;
  bool consumeExtraTube() => true;
  bool consumeShuffle() => true;
  bool consumeAutoSort() => true;

  // bool consumeHint() {
  //   if (premium) return true;
  //   if (hints <= 0) return false;
  //   hints -= 1;
  //   _save();
  //   notifyListeners();
  //   return true;
  // }

  void grantExtraTube([int n = 1]) {
    extraTubes += n;
    _save();
    notifyListeners();
  }

  Future<bool> simulateRewardedAd() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return true;
  }

  bool get showBanners => false; // ads disabled for now
  bool shouldShowInterstitial() => false; // ads disabled for now

  // bool get showBanners => !premium;
  // bool shouldShowInterstitial() {
  //   if (premium) return false;
  //   return levelsSinceAd >= 4;
  // }

  void markInterstitialShown() {
    levelsSinceAd = 0;
    _save();
  }

  void activatePremium() {
    premium = true;
    hints += 10;
    extraTubes += 5;
    shuffles += 5;
    autoSorts += 5;
    coins += 500;
    unlockTheme(ThemeId.neon);
    unlockTheme(ThemeId.galaxy);
    unlockTheme(ThemeId.gold);
    _save();
    notifyListeners();
  }

  void restorePurchases() {
    notifyListeners();
  }

  int rewardForDay(int day) {
    switch (day) {
      case 0:
        return 50;
      case 1:
        return 75;
      case 2:
        return -1;
      case 3:
        return 100;
      case 4:
        return -2;
      case 5:
        return 150;
      default:
        return 300;
    }
  }

  void claimDailyReward() {
    if (!canClaimReward) return;
    final today = _today();
    final yesterday = todayDate.subtract(const Duration(days: 1));
    final y =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    if (lastRewardDay.isEmpty || lastRewardDay == y) {
      if (lastRewardDay == y) {
        rewardIndex = (rewardIndex + 1) % 7;
        streak += 1;
      } else if (lastRewardDay.isEmpty) {
        rewardIndex = 0;
        streak = 1;
      }
    } else {
      rewardIndex = 0;
      streak = 1;
    }
    final r = rewardForDay(rewardIndex);
    if (r == -1) {
      hints += 1;
    } else if (r == -2) {
      extraTubes += 1;
    } else {
      coins += r;
      if (rewardIndex == 6) unlockTheme(ThemeId.crystal);
    }
    lastRewardDay = today;
    _unlockAchievements();
    _save();
    notifyListeners();
  }

  void missStreakKeepWithAd() {
    streak = max(1, streak);
    lastRewardDay = _today();
    _save();
    notifyListeners();
  }

  bool consumeDailyAttempt() => true; // unlimited for now

  // bool consumeDailyAttempt() {
  //   _refreshDailyWindow();
  //   ...
  // }

  int completeClassic({
    required int level,
    required int moves,
    required int minMoves,
    required int seconds,
  }) {
    final star = starsForMoves(moves, minMoves);
    final idx = level - 1;
    final previous = stars[idx];
    final first = previous == 0;
    final improved = star > previous;
    if (improved) stars[idx] = star;
    if (first) completedCount += 1;
    if (star == 3 && previous < 3) perfectCount += 1;

    var reward = 10 + (level ~/ 10);
    if (star == 3) reward += 5;
    if (LevelCatalog.specFor(level).special == SpecialKind.bonusCoins) {
      reward += 40;
    }
    if (LevelCatalog.specFor(level).special == SpecialKind.boss) {
      reward += 25;
    }
    final granted = first
        ? reward
        : improved
            ? 5
            : 2;
    coins += granted;
    if (level >= currentLevel) currentLevel = min(LevelCatalog.totalLevels, level + 1);
    highestUnlocked = max(highestUnlocked, currentLevel);
    if (first) levelsSinceAd += 1;
    _unlockAchievements();
    _save();
    notifyListeners();
    return granted;
  }

  void completeDaily(int star) {
    dailyWins += 1;
    coins += 50 + star * 10;
    _unlockAchievements();
    _save();
    notifyListeners();
  }

  void _unlockAchievements() {
    void give(String id) {
      if (unlockedAchievements.contains(id)) return;
      unlockedAchievements.add(id);
      final def = achievementsCatalog.firstWhere((a) => a.id == id);
      coins += def.coins;
    }

    if (completedCount >= 1) give('first');
    if (completedCount >= 10) give('l10');
    if (completedCount >= 50) give('l50');
    if (completedCount >= 100) give('l100');
    if (completedCount >= 250) give('l250');
    if (completedCount >= 500) give('l500');
    if (perfectCount >= 10) give('p10');
    if (perfectCount >= 50) give('p50');
    if (dailyWins >= 7) give('daily_master');
    if (streak >= 7) give('s7');
    if (streak >= 30) give('s30');
  }

  Map<String, dynamic> debugDump() => {
        'coins': coins,
        'level': currentLevel,
      };

  String encodeProgress() => jsonEncode(debugDump());
}
