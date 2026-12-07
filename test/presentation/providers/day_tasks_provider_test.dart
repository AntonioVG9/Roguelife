import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/providers/day_tasks_provider.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';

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
  Future<ProviderContainer> createContainer(List<Task> tasks) async {
    final repository = InMemoryTaskRepository();
    for (final task in tasks) {
      await repository.addTask(task);
    }
    final container = ProviderContainer(
      overrides: [taskRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(taskListProvider.future);
    return container;
  }

  final tuesday = CalendarDay.fromDate(DateTime(2026, 12, 1));
  final wednesday = CalendarDay.fromDate(DateTime(2026, 12, 2));

  test('devuelve solo las tareas planificadas para ese día', () async {
    final container = await createContainer([
      buildTask('a', DateTime(2026, 12, 1)),
      buildTask('b', DateTime(2026, 12, 1)),
      buildTask('c', DateTime(2026, 12, 2)),
    ]);

    final tasks = container.read(dayTasksProvider(tuesday)).requireValue;

    expect(tasks.map((t) => t.id), ['a', 'b']);
  });

  test('un día sin tareas devuelve una lista vacía', () async {
    final container = await createContainer([
      buildTask('a', DateTime(2026, 12, 1)),
    ]);

    final tasks = container.read(dayTasksProvider(wednesday)).requireValue;

    expect(tasks, isEmpty);
  });

  test('incluye tanto las tareas hechas como las pendientes', () async {
    final container = await createContainer([
      buildTask('hecha', DateTime(2026, 12, 1)).complete(DateTime(2026, 12, 1)),
      buildTask('pendiente', DateTime(2026, 12, 1)),
    ]);

    final tasks = container.read(dayTasksProvider(tuesday)).requireValue;

    expect(tasks, hasLength(2));
  });
}