import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/catalog.dart';
import '../game/engine.dart';
import '../l10n/strings.dart';
import '../state/app_controller.dart';
import '../theme/visuals.dart';
import '../widgets/glass_tube.dart';
import '../widgets/glossy_ball.dart';
import '../widgets/ui_kit.dart';
import 'settings_screen.dart';

class GameplayArgs {
  const GameplayArgs({
    required this.mode,
    this.level = 1,
    this.endlessRound = 1,
  });

  final PlayMode mode;
  final int level;
  final int endlessRound;
}

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.args});
  final GameplayArgs args;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _Fly {
  _Fly(this.color, this.from, this.to);
  final int color;
  final Offset from;
  final Offset to;
}

class _GameplayScreenState extends State<GameplayScreen>
    with TickerProviderStateMixin {
  GeneratedLevel? _level;
  PuzzleState? _state;
  final _history = <PourMove>[];
  int? _selected;
  int? _hintFrom;
  int? _hintTo;
  int _moves = 0;
  int _seconds = 0;
  Timer? _timer;
  bool _loading = true;
  bool _paused = false;
  bool _won = false;
  bool _failed = false;
  bool _showTutorial = false;
  bool _usedExtra = false;
  int _freeUndos = 5;
  int _bounceTube = -1;
  double _bounce = 0;
  _Fly? _fly;
  late AnimationController _flyCtrl;
  late AnimationController _bounceCtrl;
  final _playKey = GlobalKey();
  final _tubeKeys = <GlobalKey>[];
  int _endlessScore = 0;
  int _round = 1;
  int _stars = 0;
  int _reward = 0;
  // bool _doubled = false;

  int get _timeLimit => widget.args.mode == PlayMode.timeAttack ? 90 : 0;

  @override
  void initState() {
    super.initState();
    _flyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          setState(() => _fly = null);
        }
      });
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(() {
        setState(() {
          _bounce = sin(_bounceCtrl.value * pi) * -10;
        });
      });
    _round = widget.args.endlessRound;
    _boot();
  }

  Future<void> _boot() async {
    await _loadPuzzle();
    if (!mounted) return;
    final app = context.read<AppController>();
    _showTutorial =
        widget.args.mode == PlayMode.classic && widget.args.level == 1;
    _timer?.cancel();
    _seconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused || _won || _failed) return;
      setState(() => _seconds++);
      if (_timeLimit > 0 && _seconds >= _timeLimit) {
        setState(() => _failed = true);
      }
    });
    app.click();
  }

  Future<void> _loadPuzzle({bool restart = false}) async {
    setState(() {
      _loading = true;
      _won = false;
      _failed = false;
      _selected = null;
      _hintFrom = null;
      _hintTo = null;
      _history.clear();
      _moves = 0;
      _usedExtra = false;
      _freeUndos = 5;
      if (!restart) _seconds = 0;
    });
    GeneratedLevel gen;
    switch (widget.args.mode) {
      case PlayMode.classic:
        gen = await compute(LevelCatalog.build, widget.args.level);
        break;
      case PlayMode.daily:
        gen = await compute(_dailyKey, _dateKey(DateTime.now()));
        break;
      case PlayMode.timeAttack:
        gen = await compute(
          LevelCatalog.timeChallenge,
          DateTime.now().millisecondsSinceEpoch,
        );
        break;
      case PlayMode.endless:
        gen = await compute(LevelCatalog.endless, _round);
        break;
    }
    if (!mounted) return;
    _level = gen;
    _state = gen.state.copy();
    _tubeKeys
      ..clear()
      ..addAll(List.generate(_state!.tubeCount, (_) => GlobalKey()));
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flyCtrl.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  Future<void> _tapTube(int i) async {
    if (_loading || _won || _failed || _paused || _fly != null) return;
    final app = context.read<AppController>();
    final state = _state!;
    if (_selected == null) {
      if (state.tubes[i].isEmpty || state.isCompleteTube(i)) {
        app.click();
        return;
      }
      setState(() => _selected = i);
      app.click();
      return;
    }
    if (_selected == i) {
      setState(() => _selected = null);
      return;
    }
    final move = state.tryPour(_selected!, i);
    if (move == null) {
      if (state.tubes[i].isNotEmpty && !state.isCompleteTube(i)) {
        setState(() => _selected = i);
      } else {
        setState(() => _selected = null);
      }
      app.click();
      return;
    }
    await _animatePour(move);
  }

  Future<void> _animatePour(PourMove move) async {
    final app = context.read<AppController>();
    final state = _state!;
    final color = state.tubes[move.from].last;
    Offset? a;
    Offset? b;
    try {
      final fromBox =
          _tubeKeys[move.from].currentContext?.findRenderObject() as RenderBox?;
      final toBox =
          _tubeKeys[move.to].currentContext?.findRenderObject() as RenderBox?;
      final playBox =
          _playKey.currentContext?.findRenderObject() as RenderBox?;
      if (fromBox != null && toBox != null && playBox != null) {
        a = playBox.globalToLocal(
          fromBox.localToGlobal(Offset(fromBox.size.width / 2, 16)),
        );
        b = playBox.globalToLocal(
          toBox.localToGlobal(
            Offset(
              toBox.size.width / 2,
              toBox.size.height -
                  (state.tubes[move.to].length + 1) *
                      (toBox.size.height / (state.capacity + 1.2)),
            ),
          ),
        );
      }
    } catch (_) {}

    final src = state.tubes[move.from];
    final poured = src.sublist(src.length - move.count);
    src.removeRange(src.length - move.count, src.length);
    _history.add(move);
    _moves++;
    _hintFrom = null;
    _hintTo = null;
    _selected = null;
    app.thud();
    setState(() {});

    if (a != null && b != null) {
      setState(() => _fly = _Fly(color, a!, b!));
      _flyCtrl.forward(from: 0);
      await Future<void>.delayed(const Duration(milliseconds: 280));
    }
    state.tubes[move.to].addAll(poured);
    _bounceTube = move.to;
    _bounceCtrl.forward(from: 0);
    if (state.isSolved) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      _onWin();
    } else {
      setState(() {});
    }
  }

  void _onWin() {
    if (_won) return;
    final app = context.read<AppController>();
    app.successHaptic();
    final minMoves = _level?.minMoves ?? max(4, _moves);
    _stars = starsForMoves(_moves, minMoves);
    if (widget.args.mode == PlayMode.classic) {
      _reward = app.completeClassic(
        level: widget.args.level,
        moves: _moves,
        minMoves: minMoves,
        seconds: _seconds,
      );
    } else if (widget.args.mode == PlayMode.daily) {
      _reward = 50 + _stars * 10;
      app.completeDaily(_stars);
    } else if (widget.args.mode == PlayMode.endless) {
      _endlessScore += (200 + _round * 15 - _moves * 2 - _seconds).clamp(10, 9999);
    } else {
      _reward = 20 + _stars * 5;
      app.addCoins(_reward);
    }
    setState(() => _won = true);
    // final app2 = context.read<AppController>();
    // if (app2.shouldShowInterstitial()) {
    //   WidgetsBinding.instance.addPostFrameCallback((_) => _showInterstitial());
    // }
  }

  // Future<void> _showInterstitial() async { ... ads disabled ... }

  Future<void> _undo() async {
    if (_history.isEmpty || _won || _fly != null) return;
    final app = context.read<AppController>();
    if (_freeUndos <= 0 && !app.premium) {
      final ok = await _spendOrAd(app, 10, grant: () {});
      if (!ok) return;
    } else if (!app.premium) {
      _freeUndos--;
    }
    final m = _history.removeLast();
    _state!.undoInPlace(m);
    _moves = max(0, _moves - 1);
    setState(() {});
    app.click();
  }

  Future<void> _hint() async {
    final app = context.read<AppController>();
    final s = S(app.language);
    var allowed = app.premium || app.consumeHint();
    if (!allowed) {
      allowed = await _spendOrAd(app, 30, grant: () {});
    }
    if (!allowed) return;
    final result = Solver.solve(_state!.copy(), maxNodes: 100000);
    if (result?.first == null) {
      _toast(s.noHint);
      return;
    }
    setState(() {
      _hintFrom = result!.first!.from;
      _hintTo = result.first!.to;
      _selected = _hintFrom;
    });
    app.click();
  }

  Future<void> _extra() async {
    if (_usedExtra) return;
    final app = context.read<AppController>();
    var allowed = app.premium || app.consumeExtraTube();
    if (!allowed) {
      allowed = await _spendOrAd(app, 50, grant: () {});
    }
    if (!allowed) return;
    _state!.tubes.add([]);
    _tubeKeys.add(GlobalKey());
    _usedExtra = true;
    _toast(S(app.language).extraAdded);
    setState(() {});
  }

  Future<void> _shuffle() async {
    final app = context.read<AppController>();
    var allowed = app.premium || app.consumeShuffle();
    if (!allowed) {
      allowed = await _spendOrAd(app, 40, grant: () {});
    }
    if (!allowed) return;
    final spec = _level!.spec;
    final gen = PuzzleGenerator(DateTime.now().millisecondsSinceEpoch)
        .generate(spec);
    _state = gen.state.copy();
    _level = gen;
    _history.clear();
    _toast(S(app.language).shuffled);
    setState(() {});
  }

  Future<void> _autoSort() async {
    final app = context.read<AppController>();
    var allowed = app.premium || app.consumeAutoSort();
    if (!allowed) {
      allowed = await _spendOrAd(app, 80, grant: () {});
    }
    if (!allowed) return;
    final result = Solver.solve(_state!.copy(), maxNodes: 120000);
    if (result == null) return;
    final take = min(3, result.moves.length);
    for (var i = 0; i < take; i++) {
      await _animatePour(result.moves[i]);
      if (_won) break;
    }
  }

  Future<bool> _spendOrAd(
    AppController app,
    int cost, {
    required VoidCallback grant,
  }) async {
    final s = S(app.language);
    final choice = await showAppPopup<String>(
      context: context,
      visuals: app.visuals,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.hint, style: kTitle(20)),
          const SizedBox(height: 16),
          GlowButton(
            label: '${s.useCoins} ($cost)',
            color: app.visuals.playCta,
            expand: true,
            onTap: () => Navigator.pop(context, 'coins'),
          ),
          // GlowButton(
          //   label: s.watchFor,
          //   color: app.visuals.accent2,
          //   expand: true,
          //   onTap: () => Navigator.pop(context, 'ad'),
          // ),
        ],
      ),
    );
    if (choice == 'coins') {
      if (!app.spend(cost)) {
        _toast(s.notEnough);
        return false;
      }
      grant();
      return true;
    }
    if (choice == 'ad') {
      final ok = await app.simulateRewardedAd();
      if (ok) {
        grant();
        _toast(s.rewarded);
        return true;
      }
    }
    return false;
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _next() async {
    if (widget.args.mode == PlayMode.classic) {
      final n = min(LevelCatalog.totalLevels, widget.args.level + 1);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        fadeRoute(GameplayScreen(
          args: GameplayArgs(mode: PlayMode.classic, level: n),
        )),
      );
    } else if (widget.args.mode == PlayMode.endless) {
      setState(() => _round++);
      await _loadPuzzle();
    } else {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = S(app.language);
    final v = app.visuals;
    final title = switch (widget.args.mode) {
      PlayMode.classic => '${s.level} ${widget.args.level}',
      PlayMode.daily => s.daily,
      PlayMode.timeAttack => s.timeChallenge,
      PlayMode.endless => '${s.round} $_round',
    };

    return Directionality(
      textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: GameBackground(
          visuals: v,
          child: SafeArea(
            child: Stack(
              key: _playKey,
              children: [
                Column(
                  children: [
                    _topBar(app, s, v, title),
                    Expanded(child: _board(app, v)),
                    _bottomBar(app, s, v),
                  ],
                ),
                if (_fly != null) _flyingBall(app),
                if (_loading)
                  const Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white70),
                    ),
                  ),
                if (_paused) _pause(app, s, v),
                if (_won) _win(app, s, v),
                if (_failed) _fail(app, s, v),
                if (_showTutorial) _tutorial(app, s, v),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _flyingBall(AppController app) {
    return AnimatedBuilder(
      animation: _flyCtrl,
      builder: (_, _) {
        final t = Curves.easeInOut.transform(_flyCtrl.value);
        final p = Offset.lerp(_fly!.from, _fly!.to, t)!;
        final arc = Offset(p.dx, p.dy - sin(t * pi) * 70);
        return Positioned(
          left: arc.dx - 18,
          top: arc.dy - 18,
          child: GlossyBall(
            colorIndex: _fly!.color,
            size: 36,
            showPattern: app.patterns,
            premiumShine: app.premium,
          ),
        );
      },
    );
  }

  Widget _topBar(AppController app, S s, GameVisuals v, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.pause_rounded,
            onTap: () => setState(() => _paused = true),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.args.mode == PlayMode.classic ? s.level.toUpperCase() : title.toUpperCase(),
                  style: kBody(11, color: Colors.white54, weight: FontWeight.w800),
                ),
                Text(
                  widget.args.mode == PlayMode.classic ? '${widget.args.level}' : title,
                  style: kTitle(22),
                ),
              ],
            ),
          ),
          if (widget.args.mode == PlayMode.timeAttack)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  _fmt(max(0, _timeLimit - _seconds)),
                  style: kTitle(14, color: v.playCta),
                ),
              ),
            ),
          CoinBadge(coins: app.coins),
        ],
      ),
    );
  }

  Widget _board(AppController app, GameVisuals v) {
    if (_state == null) return const SizedBox.expand();
    final n = _state!.tubeCount;

    return LayoutBuilder(
      builder: (context, box) {
        final cols = n <= 4 ? n : (n <= 6 ? 3 : (n <= 8 ? 4 : (n <= 12 ? 5 : 6)));
        final rows = (n / cols).ceil();
        const hPad = 18.0;
        const vPad = 12.0;
        const spacing = 12.0;
        const runSpacing = 20.0;
        final maxW = (box.maxWidth - hPad * 2 - spacing * (cols - 1)) / cols;
        var maxH = (box.maxHeight - vPad * 2 - runSpacing * (rows - 1)) / rows;
        if (!maxH.isFinite || maxH <= 0) maxH = 200;
        var tubeW = maxW.clamp(44.0, 76.0);
        var tubeH = (tubeW * 3.2).clamp(132.0, maxH);
        if (tubeH > maxH) {
          tubeH = maxH;
          tubeW = (tubeH / 3.15).clamp(44.0, maxW);
        }

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(hPad, vPad, hPad, vPad),
            child: Wrap(
              spacing: spacing,
              runSpacing: runSpacing,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < n; i++)
                  GestureDetector(
                    onTap: () => _tapTube(i),
                    child: AnimatedScale(
                      scale: _selected == i ? 1.05 : 1,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      child: GlassTube(
                        key: _tubeKeys.length > i ? _tubeKeys[i] : ValueKey(i),
                        balls: _state!.tubes[i],
                        capacity: _state!.capacity,
                        visuals: v,
                        selected: _selected == i,
                        hinted: _hintFrom == i || _hintTo == i,
                        showPattern: app.patterns,
                        premiumBalls: app.premium,
                        width: tubeW,
                        height: tubeH,
                        bounce: _bounceTube == i ? _bounce : 0,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bottomBar(AppController app, S s, GameVisuals v) {
    Widget item(IconData icon, String label, VoidCallback onTap) {
      return Expanded(
        child: PressScale(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(height: 5),
              Text(label, style: kBody(11, color: Colors.white70, weight: FontWeight.w700)),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        radius: 24,
        child: Row(
          children: [
            item(Icons.undo_rounded, s.undo, _undo),
            item(Icons.refresh_rounded, s.restart, () => _loadPuzzle(restart: true)),
            item(Icons.lightbulb_outline_rounded, s.hint, _hint),
            item(Icons.add_box_outlined, s.extraTube, _extra),
          ],
        ),
      ),
    );
  }

  Widget _pause(AppController app, S s, GameVisuals v) {
    return _scrim(
      child: PopupCard(
        visuals: v,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.pause, style: kTitle(26)),
            const SizedBox(height: 20),
            GlowButton(label: s.resume, color: v.playCta, expand: true, onTap: () => setState(() => _paused = false)),
            const SizedBox(height: 10),
            GlowButton(
              label: s.restart,
              color: Colors.white,
              expand: true,
              onTap: () {
                setState(() => _paused = false);
                _loadPuzzle(restart: true);
              },
            ),
            const SizedBox(height: 10),
            GlowButton(
              label: s.settings,
              color: v.accent2,
              expand: true,
              onTap: () {
                Navigator.push(context, fadeRoute(const SettingsScreen()));
              },
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () async {
                    setState(() => _paused = false);
                    await _shuffle();
                  },
                  child: Text(s.shuffle, style: kBody(13, color: Colors.white54)),
                ),
                TextButton(
                  onPressed: () async {
                    setState(() => _paused = false);
                    await _autoSort();
                  },
                  child: Text(s.autoSort, style: kBody(13, color: Colors.white54)),
                ),
              ],
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.exitLevel, style: kBody(14, color: Colors.white54)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _win(AppController app, S s, GameVisuals v) {
    return _scrim(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: IgnorePointer(child: ConfettiBurst())),
          PopupCard(
            visuals: v,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(s.levelComplete, textAlign: TextAlign.center, style: kTitle(24)),
                const SizedBox(height: 12),
                StarRow(stars: _stars, size: 36, animated: true),
                const SizedBox(height: 14),
                Text('${s.moves}  $_moves    ${s.time}  ${_fmt(_seconds)}', style: kBody(14)),
                if (widget.args.mode == PlayMode.endless)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('${s.score}: $_endlessScore', style: kTitle(16)),
                  ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 500),
                  builder: (_, t, _) => Opacity(
                    opacity: t,
                    child: Text('+$_reward', style: kTitle(20, color: const Color(0xFFFFD54F))),
                  ),
                ),
                const SizedBox(height: 18),
                GlowButton(label: s.nextLevel, color: v.playCta, expand: true, onTap: _next),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    setState(() => _won = false);
                    _loadPuzzle(restart: true);
                  },
                  child: Text(s.replay, style: kBody(14, color: Colors.white70)),
                ),
                // if (!app.premium && !_doubled)
                //   TextButton(
                //     onPressed: () async {
                //       final ok = await app.simulateRewardedAd();
                //       if (ok) {
                //         app.addCoins(_reward);
                //         setState(() => _doubled = true);
                //       }
                //     },
                //     child: Text(s.watchAd, style: kBody(13, color: Colors.white54)),
                //   ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fail(AppController app, S s, GameVisuals v) {
    return _scrim(
      child: PopupCard(
        visuals: v,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.fail, style: kTitle(24)),
            const SizedBox(height: 16),
            GlowButton(
              label: s.retry,
              color: v.playCta,
              expand: true,
              onTap: () {
                setState(() => _failed = false);
                _loadPuzzle(restart: true);
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.home, style: kBody(14, color: Colors.white54)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tutorial(AppController app, S s, GameVisuals v) {
    return _scrim(
      child: PopupCard(
        visuals: v,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.tutorialTitle, style: kTitle(22)),
            const SizedBox(height: 10),
            Text(s.tutorialBody, textAlign: TextAlign.center, style: kBody(15)),
            const SizedBox(height: 18),
            GlowButton(
              label: s.gotIt,
              color: v.playCta,
              expand: true,
              onTap: () => setState(() => _showTutorial = false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scrim({required Widget child}) {
    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (_, t, _) => ColoredBox(
          color: Colors.black.withValues(alpha: 0.74 * t),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: PopupScale(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

String _fmt(int sec) {
  final m = sec ~/ 60;
  final s = sec % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

int _dateKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

GeneratedLevel _dailyKey(int key) {
  final y = key ~/ 10000;
  final m = (key % 10000) ~/ 100;
  final d = key % 100;
  return LevelCatalog.dailyFor(DateTime(y, m, d));
}
