import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/game/level_scale.dart';

void main() {
  group('LevelProgress.fraction', () {
    test('vale cero justo al subir de nivel', () {
      final progress = LevelScale.progressFor(LevelScale.totalXpToReach(3));

      expect(progress.fraction, 0);
    });

    test('siempre está entre 0 y 1, sin llegar nunca a 1', () {
      for (var xp = 0; xp <= 3000; xp++) {
        final fraction = LevelScale.progressFor(xp).fraction;

        expect(fraction, greaterThanOrEqualTo(0));
        expect(fraction, lessThan(1));
      }
    });
  });
}