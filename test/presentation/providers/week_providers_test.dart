import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';
import 'package:roguelife/presentation/providers/week_providers.dart';

Task buildTask(String id, DateTime scheduledOn) {
  return Task(
    id: id,
    title: 'Tarea $id',
    description: '',
    createdAt: DateTime(2026, 11, 1),
    scheduledFor: CalendarDay.fromDate(scheduledOn),
    difficulty: TaskDifficulty.easy,
    category: TaskCategory.physical,
  );
}

void main() {
  // Miércoles 2 de diciembre de 2026: la semana va del 30/11 al 6/12.
  final fixedNow = DateTime(2026, 12, 2, 12);

  Future<ProviderContainer> createContainer(List<Task> tasks) async {
    final repository = InMemoryTaskRepository();
    for (final task in tasks) {
      await repository.addTask(task);
    }
    final container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repository),
        clockProvider.overrideWithValue(() => fixedNow),
      ],
    );
    addTearDown(container.dispose);
    await container.read(taskListProvider.future);
    return container;
  }

  test('la semana actual y el día de hoy salen del reloj', () async {
    final container = await createContainer([]);

    expect(container.read(currentWeekProvider).start, DateTime(2026, 11, 30));
    expect(
      container.read(todayProvider),
      CalendarDay.fromDate(DateTime(2026, 12, 2)),
    );
  });

  test('agrupa las tareas por día previsto y siempre hay siete días', () async {
    final container = await createContainer([
      buildTask('a', DateTime(2026, 12, 1)),
      buildTask('b', DateTime(2026, 12, 1)),
      buildTask('c', DateTime(2026, 12, 2)),
    ]);

    final byDay = container.read(weekTasksProvider).requireValue;

    expect(byDay, hasLength(7));
    expect(byDay[CalendarDay.fromDate(DateTime(2026, 12, 1))], hasLength(2));
    expect(byDay[CalendarDay.fromDate(DateTime(2026, 12, 2))], hasLength(1));
    expect(byDay[CalendarDay.fromDate(DateTime(2026, 12, 3))], isEmpty);
  });

  test('deja fuera las tareas planificadas para otras semanas', () async {
    final container = await createContainer([
      buildTask('esta-semana', DateTime(2026, 12, 4)),
      buildTask('semana-siguiente', DateTime(2026, 12, 9)),
    ]);

    final byDay = container.read(weekTasksProvider).requireValue;
    final total = byDay.values.fold(0, (sum, tasks) => sum + tasks.length);

    expect(total, 1);
  });
}