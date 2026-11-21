import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';

void main() {
  group('TaskDifficulty', () {
    test('todas las dificultades dan XP positivo', () {
      for (final difficulty in TaskDifficulty.values) {
        expect(difficulty.xp, greaterThan(0));
      }
    });

    test('a mayor dificultad, más XP', () {
      expect(TaskDifficulty.medium.xp, greaterThan(TaskDifficulty.easy.xp));
      expect(TaskDifficulty.hard.xp, greaterThan(TaskDifficulty.medium.xp));
    });
  });
}