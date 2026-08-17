import 'package:color_sort_puzzle/game/catalog.dart';
import 'package:color_sort_puzzle/game/engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('generated beginner level is solvable', () {
    final level = LevelCatalog.build(1);
    expect(level.state.isSolved, isFalse);
    final solved = Solver.solve(level.state, maxNodes: 40000);
    expect(solved, isNotNull);
    var state = level.state.copy();
    for (final m in solved!.moves) {
      state.applyInPlace(m);
    }
    expect(state.isSolved, isTrue);
  });

  test('early progression levels generate', () {
    for (final id in [5, 12, 21, 25]) {
      final level = LevelCatalog.build(id);
      expect(level.state.tubes, isNotEmpty, reason: 'level $id');
      expect(level.minMoves, greaterThan(0), reason: 'level $id');
    }
  });

  test('star thresholds never make 3 stars impossible', () {
    expect(starsForMoves(5, 5), 3);
    expect(starsForMoves(threeStarLimit(10), 10), 3);
    expect(starsForMoves(twoStarLimit(10) + 1, 10), 1);
  });

  test('level 25 is special', () {
    expect(LevelCatalog.specFor(25).special, isNotNull);
    expect(LevelCatalog.specFor(100).special, SpecialKind.boss);
  });
}
