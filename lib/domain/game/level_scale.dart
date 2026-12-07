import 'package:roguelife/domain/game/game_rules.dart';

class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,

  });

  /// Nivel actual, desde 1.
  final int level;

  /// XP ganado dentro del nivel actual.
  final int xpIntoLevel;

  /// XP total que cuesta pasar del nivel actual al siguiente.
  final int xpForNextLevel;

  double get fraction => xpIntoLevel / xpForNextLevel;
}

abstract final class LevelScale {
  /// XP que cuesta pasar de [level] al siguiente.
  static int xpForStep(int level) {
    if (level < 1) throw ArgumentError('El nivel mínimo es 1.');
    var step = GameRules.firstLevelXp;
    for (var i = 1; i < level; i++) {
      step = _nextStep(step);
    }
    return step;
  }

  /// XP acumulado necesario para llegar a [level].
  static int totalXpToReach(int level) {
    if (level < 1) throw ArgumentError('El nivel mínimo es 1.');
    var total = 0;
    var step = GameRules.firstLevelXp;
    for (var i = 1; i < level; i++) {
      total += step;
      step = _nextStep(step);
    }
    return total;
  }

  /// Nivel y progreso que corresponden a [totalXp] acumulado.
  static LevelProgress progressFor(int totalXp) {
    if (totalXp < 0) throw ArgumentError('El XP no puede ser negativo.');
    var level = 1;
    var remaining = totalXp;
    var step = GameRules.firstLevelXp;
    while (remaining >= step) {
      remaining -= step;
      step = _nextStep(step);
      level++;
    }
    return LevelProgress(
      level: level,
      xpIntoLevel: remaining,
      xpForNextLevel: step,
    );
  }

  static int _nextStep(int step) =>
      (step * GameRules.levelGrowthPercent + 50) ~/ 100;
}