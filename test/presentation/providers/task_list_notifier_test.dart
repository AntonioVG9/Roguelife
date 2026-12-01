import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(InMemoryTaskRepository()),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  Future<void> addSampleTask(TaskListNotifier notifier) {
    return notifier.addTask(
      title: 'Correr',
      difficulty: TaskDifficulty.easy,
      category: TaskCategory.physical,
    );
  }

  group('TaskListNotifier', () {
    test('empieza con la lista vacía', () async {
      final tasks = await container.read(taskListProvider.future);

      expect(tasks, isEmpty);
    });

    test('addTask añade una tarea a la lista', () async {
      await container.read(taskListProvider.future);

      await addSampleTask(container.read(taskListProvider.notifier));

      final tasks = container.read(taskListProvider).requireValue;
      expect(tasks, hasLength(1));
      expect(tasks.first.title, 'Correr');
    });

    test('addTask guarda la dificultad y la categoría elegidas', () async {
      await container.read(taskListProvider.future);

      await container.read(taskListProvider.notifier).addTask(
        title: 'Estudiar',
        difficulty: TaskDifficulty.hard,
        category: TaskCategory.intellect,
      );

      final task = container.read(taskListProvider).requireValue.single;
      expect(task.difficulty, TaskDifficulty.hard);
      expect(task.category, TaskCategory.intellect);
    });

    test('toggleTask guarda cuándo se completó y lo borra al desmarcar',
            () async {
          await container.read(taskListProvider.future);
          final notifier = container.read(taskListProvider.notifier);
          await addSampleTask(notifier);
          final task = container.read(taskListProvider).requireValue.first;

          await notifier.toggleTask(task);
          final completed = container.read(taskListProvider).requireValue.first;

          expect(completed.isCompleted, true);
          expect(completed.completedAt, isNotNull);

          await notifier.toggleTask(completed);
          final reopened = container.read(taskListProvider).requireValue.first;

          expect(reopened.isCompleted, false);
          expect(reopened.completedAt, isNull);
        });

    test('deleteTask elimina la tarea', () async {
      await container.read(taskListProvider.future);
      final notifier = container.read(taskListProvider.notifier);
      await addSampleTask(notifier);
      final task = container.read(taskListProvider).requireValue.first;

      await notifier.deleteTask(task.id);

      expect(container.read(taskListProvider).requireValue, isEmpty);
    });
  });
}