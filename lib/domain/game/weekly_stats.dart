import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/game/game_week.dart';

class WeeklyStats {
  WeeklyStats(Map<TaskCategory, int> xp)
      : xpByCategory = Map.unmodifiable({
    for (final category in TaskCategory.values) category: xp[category] ?? 0,
  });

  factory WeeklyStats.fromTasks(Iterable<Task> tasks, GameWeek week) {
    final totals = {for (final category in TaskCategory.values) category: 0};
    for (final task in tasks) {
      final completedAt = task.completedAt;
      if (completedAt == null || !week.contains(completedAt)) continue;
      totals[task.category] = totals[task.category]! + task.difficulty.xp;
    }
    return WeeklyStats(totals);
  }

  final Map<TaskCategory, int> xpByCategory;

  int xpOf(TaskCategory category) => xpByCategory[category]!;

  int get total => xpByCategory.values.fold(0, (sum, xp) => sum + xp);
}