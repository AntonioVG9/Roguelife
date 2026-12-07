import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';
import 'package:roguelife/presentation/providers/weekly_stats_provider.dart';

Task buildTask({
  required String id,
  required TaskCategory category,
  required TaskDifficulty difficulty,
}) {
  return Task(
    id: id,
    title: 'Tarea $id',
    description: '',
    createdAt: DateTime(2026, 11, 1),
    scheduledFor: CalendarDay.fromDate(DateTime(2026, 12, 2)),
    difficulty: difficulty,
    category: category,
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

  test('sin tareas, todas las estadísticas semanales valen cero', () async {
    final container = await createContainer([]);

    final stats = container.read(weeklyStatsProvider).requireValue;

    expect(stats.total, 0);
  });

  test('suma solo las tareas completadas durante la semana actual', () async {
    final container = await createContainer([
      buildTask(
        id: 'esta-semana',
        category: TaskCategory.physical,
        difficulty: TaskDifficulty.hard,
      ).complete(DateTime(2026, 12, 1, 9)),
      buildTask(
        id: 'semana-siguiente',
        category: TaskCategory.physical,
        difficulty: TaskDifficulty.hard,
      ).complete(DateTime(2026, 12, 8, 9)),
      buildTask(
        id: 'pendiente',
        category: TaskCategory.physical,
        difficulty: TaskDifficulty.hard,
      ),
    ]);

    final stats = container.read(weeklyStatsProvider).requireValue;

    expect(stats.xpOf(TaskCategory.physical), TaskDifficulty.hard.xp);
    expect(stats.total, TaskDifficulty.hard.xp);
  });
}