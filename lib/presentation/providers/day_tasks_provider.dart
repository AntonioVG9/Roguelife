import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';

/// Las tareas planificadas para un día concreto, hechas o pendientes.
final dayTasksProvider =
Provider.family<AsyncValue<List<Task>>, CalendarDay>((ref, day) {
  return ref
      .watch(taskListProvider)
      .whenData((tasks) => tasks.where((t) => t.scheduledFor == day).toList());
});