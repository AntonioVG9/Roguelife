import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/domain/game/weekly_stats.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';
import 'package:roguelife/presentation/providers/week_providers.dart';

/// Estadísticas de la semana actual, calculadas a partir de las tareas.
final weeklyStatsProvider = Provider<AsyncValue<WeeklyStats>>((ref) {
  final week = ref.watch(currentWeekProvider);
  return ref
      .watch(taskListProvider)
      .whenData((tasks) => WeeklyStats.fromTasks(tasks, week));
});