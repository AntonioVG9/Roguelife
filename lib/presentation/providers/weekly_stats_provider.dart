import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/domain/game/game_week.dart';
import 'package:roguelife/domain/game/weekly_stats.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';

/// Estadísticas de la semana actual, calculadas a partir de las tareas.
final weeklyStatsProvider = Provider<AsyncValue<WeeklyStats>>((ref) {
  final now = ref.watch(clockProvider)();
  final week = GameWeek.containing(now);
  return ref
      .watch(taskListProvider)
      .whenData((tasks) => WeeklyStats.fromTasks(tasks, week));
});