import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/game/game_week.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';

/// La semana de juego actual.
final currentWeekProvider = Provider<GameWeek>((ref) {
  return GameWeek.containing(ref.watch(clockProvider)());
});

/// El día de hoy.
final todayProvider = Provider<CalendarDay>((ref) {
  return CalendarDay.fromDate(ref.watch(clockProvider)());
});

/// Las tareas de la semana actual, agrupadas por el día para el que se planificaron.
final weekTasksProvider =
Provider<AsyncValue<Map<CalendarDay, List<Task>>>>((ref) {
  final week = ref.watch(currentWeekProvider);
  return ref.watch(taskListProvider).whenData(
        (tasks) => {
      for (final day in week.days)
        day: tasks.where((task) => task.scheduledFor == day).toList(),
    },
  );
});