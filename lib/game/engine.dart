import 'dart:math';

class PourMove {
  const PourMove(this.from, this.to, this.count);
  final int from;
  final int to;
  final int count;
}

class PuzzleState {
  PuzzleState({
    required this.capacity,
    required List<List<int>> tubes,
  }) : tubes = tubes.map((t) => List<int>.from(t)).toList();

  final int capacity;
  final List<List<int>> tubes;

  int get tubeCount => tubes.length;

  PuzzleState copy() => PuzzleState(capacity: capacity, tubes: tubes);

  bool isCompleteTube(int i) {
    final t = tubes[i];
    if (t.length != capacity) return false;
    final c = t.first;
    for (final x in t) {
      if (x != c) return false;
    }
    return true;
  }

  bool get isSolved {
    for (var i = 0; i < tubes.length; i++) {
      final t = tubes[i];
      if (t.isEmpty) continue;
      if (!isCompleteTube(i)) return false;
    }
    return true;
  }

  int topRun(int i) {
    final t = tubes[i];
    if (t.isEmpty) return 0;
    final c = t.last;
    var n = 0;
    for (var k = t.length - 1; k >= 0; k--) {
      if (t[k] != c) break;
      n++;
    }
    return n;
  }

  PourMove? tryPour(int from, int to) {
    if (from == to) return null;
    if (from < 0 || to < 0 || from >= tubes.length || to >= tubes.length) {
      return null;
    }
    final src = tubes[from];
    final dst = tubes[to];
    if (src.isEmpty) return null;
    if (isCompleteTube(from)) return null;
    if (dst.length >= capacity) return null;
    final color = src.last;
    if (dst.isNotEmpty && dst.last != color) return null;
    final run = topRun(from);
    final space = capacity - dst.length;
    final count = min(run, space);
    if (count <= 0) return null;
    return PourMove(from, to, count);
  }

  List<PourMove> legalMoves() {
    final moves = <PourMove>[];
    for (var f = 0; f < tubes.length; f++) {
      if (tubes[f].isEmpty || isCompleteTube(f)) continue;
      for (var t = 0; t < tubes.length; t++) {
        final m = tryPour(f, t);
        if (m == null) continue;
        if (_isUseless(m)) continue;
        moves.add(m);
      }
    }
    return moves;
  }

  bool _isUseless(PourMove m) {
    final src = tubes[m.from];
    final dst = tubes[m.to];
    if (dst.isEmpty && src.length == m.count) return true;
    return false;
  }

  PuzzleState apply(PourMove m) {
    final next = copy();
    final src = next.tubes[m.from];
    final dst = next.tubes[m.to];
    final poured = src.sublist(src.length - m.count);
    src.removeRange(src.length - m.count, src.length);
    dst.addAll(poured);
    return next;
  }

  void applyInPlace(PourMove m) {
    final src = tubes[m.from];
    final dst = tubes[m.to];
    final poured = src.sublist(src.length - m.count);
    src.removeRange(src.length - m.count, src.length);
    dst.addAll(poured);
  }

  void undoInPlace(PourMove m) {
    final src = tubes[m.to];
    final dst = tubes[m.from];
    final poured = src.sublist(src.length - m.count);
    src.removeRange(src.length - m.count, src.length);
    dst.addAll(poured);
  }

  int canonicalHash() {
    final enc = List<int>.generate(tubes.length, _encodeTube)..sort();
    return Object.hashAll(enc);
  }

  int _encodeTube(int i) {
    var v = 0;
    for (final c in tubes[i]) {
      v = (v << 4) | (c + 1);
    }
    v = (v << 4) | tubes[i].length;
    return v;
  }

  List<List<int>> snapshot() => tubes.map(List<int>.from).toList();
}

class SolveResult {
  const SolveResult({required this.moves});
  final List<PourMove> moves;
  PourMove? get first => moves.isEmpty ? null : moves.first;
  int get length => moves.length;
}

class Solver {
  static SolveResult? solve(PuzzleState start, {int maxNodes = 120000}) {
    if (start.isSolved) return const SolveResult(moves: []);

    final visited = <int>{start.canonicalHash()};
    final queue = <PuzzleState>[start.copy()];
    final how = <int, PourMove?>{start.canonicalHash(): null};
    final prev = <int, int>{start.canonicalHash(): -1};
    var nodes = 0;
    var head = 0;
    int? solvedHash;

    while (head < queue.length) {
      final cur = queue[head++];
      final ch = cur.canonicalHash();
      if (cur.isSolved) {
        solvedHash = ch;
        break;
      }
      if (++nodes > maxNodes) break;
      final moves = cur.legalMoves()..sort(_rank);
      for (final m in moves) {
        final next = cur.apply(m);
        final nh = next.canonicalHash();
        if (!visited.add(nh)) continue;
        queue.add(next);
        how[nh] = m;
        prev[nh] = ch;
        if (next.isSolved) {
          solvedHash = nh;
          head = queue.length;
          break;
        }
      }
    }

    if (solvedHash == null) {
      return _dfs(start, maxNodes: maxNodes);
    }

    final path = <PourMove>[];
    var h = solvedHash;
    while (true) {
      final m = how[h];
      if (m == null) break;
      path.add(m);
      h = prev[h]!;
      if (h < 0) break;
    }
    return SolveResult(moves: path.reversed.toList());
  }

  static SolveResult? _dfs(PuzzleState start, {int maxNodes = 120000}) {
    final state = start.copy();
    final path = <PourMove>[];
    final visited = <int>{};
    var nodes = 0;
    var found = false;

    bool rec() {
      if (state.isSolved) return true;
      if (++nodes > maxNodes) return false;
      final h = state.canonicalHash();
      if (!visited.add(h)) return false;
      final moves = state.legalMoves()..sort(_rank);
      for (final m in moves) {
        state.applyInPlace(m);
        path.add(m);
        if (rec()) return true;
        path.removeLast();
        state.undoInPlace(m);
        if (nodes > maxNodes) return false;
      }
      return false;
    }

    found = rec();
    if (!found) return null;
    return SolveResult(moves: List<PourMove>.from(path));
  }

  static int _rank(PourMove a, PourMove b) => b.count.compareTo(a.count);
}

class LevelSpec {
  const LevelSpec({
    required this.id,
    required this.colors,
    required this.emptyTubes,
    required this.capacity,
    required this.mixSteps,
    this.special,
  });

  final int id;
  final int colors;
  final int emptyTubes;
  final int capacity;
  final int mixSteps;
  final SpecialKind? special;

  int get totalTubes => colors + emptyTubes;
}

enum SpecialKind { bonus, challenge, bonusCoins, boss }

class GeneratedLevel {
  GeneratedLevel({
    required this.spec,
    required this.state,
    required this.minMoves,
    required this.hint,
  });

  final LevelSpec spec;
  final PuzzleState state;
  final int minMoves;
  final PourMove? hint;
}

class PuzzleGenerator {
  PuzzleGenerator(this.seed);
  final int seed;

  GeneratedLevel generate(LevelSpec spec) {
    for (var attempt = 0; attempt < 28; attempt++) {
      final mix = max(3, spec.mixSteps - attempt * 3);
      final state = _scramble(spec, mix, attempt);
      if (state.isSolved) continue;
      final maxNodes = spec.colors <= 4
          ? 40000
          : spec.colors <= 6
              ? 90000
              : 140000;
      final solved = Solver.solve(state, maxNodes: maxNodes);
      if (solved != null && solved.moves.isNotEmpty) {
        return GeneratedLevel(
          spec: spec,
          state: state,
          minMoves: max(solved.length, spec.colors),
          hint: solved.first,
        );
      }
    }
    final easy = _scramble(spec, min(6, spec.mixSteps), 99);
    final solved = Solver.solve(easy, maxNodes: 80000);
    return GeneratedLevel(
      spec: spec,
      state: easy.isSolved ? _scramble(spec, 4, 100) : easy,
      minMoves: solved?.length ?? spec.colors * 3,
      hint: solved?.first,
    );
  }

  PuzzleState _scramble(LevelSpec spec, int mixSteps, int salt) {
    final rng = Random(seed + salt * 7919 + mixSteps);
    final tubes = <List<int>>[
      for (var c = 0; c < spec.colors; c++)
        List<int>.filled(spec.capacity, c, growable: true),
      for (var i = 0; i < spec.emptyTubes; i++) <int>[],
    ];
    var steps = 0;
    var guard = 0;
    while (steps < mixSteps && guard < mixSteps * 20) {
      guard++;
      final from = rng.nextInt(tubes.length);
      final to = rng.nextInt(tubes.length);
      if (from == to) continue;
      if (tubes[from].isEmpty) continue;
      if (tubes[to].length >= spec.capacity) continue;
      tubes[to].add(tubes[from].removeLast());
      steps++;
    }
    return PuzzleState(capacity: spec.capacity, tubes: tubes);
  }
}

int threeStarLimit(int minMoves) => max(minMoves + 2, (minMoves * 1.45).ceil());
int twoStarLimit(int minMoves) => max(minMoves + 6, (minMoves * 2.2).ceil());

int starsForMoves(int moves, int minMoves) {
  if (moves <= threeStarLimit(minMoves)) return 3;
  if (moves <= twoStarLimit(minMoves)) return 2;
  return 1;
}
