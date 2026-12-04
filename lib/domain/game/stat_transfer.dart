import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/game/game_rules.dart';
import 'package:roguelife/domain/game/week_outcome.dart';
import 'package:roguelife/domain/game/weekly_stats.dart';

/// La parte de [xp] que corresponde a [permille] milésimas, redondeada al
/// entero más cercano (la mitad, hacia arriba). Solo usa enteros.
int shareOf(int xp, int permille) => (xp * permille + 500) ~/ 1000;

class StatTransfer {
  StatTransfer(Map<TaskCategory, int> amounts)
      : amountByCategory = Map.unmodifiable({
    for (final category in TaskCategory.values)
      category: amounts[category] ?? 0,
  });

  factory StatTransfer.fromWeek(
      WeeklyStats stats,
      WeekOutcome outcome, {
        TaskCategory? chosen,
      }) {
    if (outcome == WeekOutcome.defeat && chosen == null) {
      throw ArgumentError('En una derrota hay que elegir una categoría.');
    }
    final permille = switch (outcome) {
      WeekOutcome.victory => GameRules.victoryTransferPermille,
      WeekOutcome.defeat => GameRules.defeatTransferPermille,
      WeekOutcome.exempt => GameRules.exemptTransferPermille,
    };
    return StatTransfer({
      for (final category in TaskCategory.values)
        if (outcome != WeekOutcome.defeat || category == chosen)
          category: shareOf(stats.xpOf(category), permille),
    });
  }

  final Map<TaskCategory, int> amountByCategory;

  int amountOf(TaskCategory category) => amountByCategory[category]!;

  int get total => amountByCategory.values.fold(0, (sum, xp) => sum + xp);
}