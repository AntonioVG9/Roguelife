import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/game/game_rules.dart';
import 'package:roguelife/domain/game/level_scale.dart';

void main() {
  group('LevelScale.progressFor', () {
    test('sin XP, se está en el nivel 1 con el progreso a cero', () {
      final progress = LevelScale.progressFor(0);

      expect(progress.level, 1);
      expect(progress.xpIntoLevel, 0);
      expect(progress.xpForNextLevel, GameRules.firstLevelXp);
    });

    test('un punto antes de alcanzar el coste, no se sube de nivel', () {
      final progress = LevelScale.progressFor(GameRules.firstLevelXp - 1);

      expect(progress.level, 1);
      expect(progress.xpIntoLevel, GameRules.firstLevelXp - 1);
    });

    test('al alcanzar el coste exacto se sube y el progreso empieza de cero', () {
      final progress = LevelScale.progressFor(GameRules.firstLevelXp);

      expect(progress.level, 2);
      expect(progress.xpIntoLevel, 0);
      expect(progress.xpForNextLevel, LevelScale.xpForStep(2));
    });

    test('el XP sobrante pasa al nivel siguiente', () {
      final progress = LevelScale.progressFor(GameRules.firstLevelXp + 10);

      expect(progress.level, 2);
      expect(progress.xpIntoLevel, 10);
    });

    test('un salto grande de XP cruza varios niveles de golpe', () {
      final atLevel5 = LevelScale.progressFor(LevelScale.totalXpToReach(5));
      final justAfter =
      LevelScale.progressFor(LevelScale.totalXpToReach(5) + 1);

      expect(atLevel5.level, 5);
      expect(atLevel5.xpIntoLevel, 0);
      expect(justAfter.level, 5);
      expect(justAfter.xpIntoLevel, 1);
    });

    test('el nivel nunca baja al ganar más XP', () {
      var previous = 1;
      for (var xp = 0; xp <= 3000; xp++) {
        final level = LevelScale.progressFor(xp).level;
        expect(level, greaterThanOrEqualTo(previous));
        previous = level;
      }
    });

    test('el progreso es coherente con el XP acumulado', () {
      for (var xp = 0; xp <= 3000; xp++) {
        final progress = LevelScale.progressFor(xp);

        expect(
          LevelScale.totalXpToReach(progress.level) + progress.xpIntoLevel,
          xp,
        );
        expect(progress.xpIntoLevel, lessThan(progress.xpForNextLevel));
      }
    });

    test('cada nivel cuesta más que el anterior', () {
      for (var level = 1; level < 30; level++) {
        expect(
          LevelScale.xpForStep(level + 1),
          greaterThan(LevelScale.xpForStep(level)),
        );
      }
    });

    test('un XP negativo es un error', () {
      expect(() => LevelScale.progressFor(-1), throwsArgumentError);
    });
  });
}