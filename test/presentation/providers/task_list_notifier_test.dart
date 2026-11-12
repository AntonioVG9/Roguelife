import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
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

  group('TaskListNotifier', () {
    test('empieza con la lista vacía', () async {
      final tasks = await container.read(taskListProvider.future);

      expect(tasks, isEmpty);
    });

    test('addTask añade una tarea a la lista', () async {
      await container.read(taskListProvider.future);

      await container.read(taskListProvider.notifier).addTask(title: 'Correr');

      final tasks = container.read(taskListProvider).requireValue;
      expect(tasks, hasLength(1));
      expect(tasks.first.title, 'Correr');
    });

    test('toggleTask alterna el estado de completada', () async {
      await container.read(taskListProvider.future);
      final notifier = container.read(taskListProvider.notifier);
      await notifier.addTask(title: 'Correr');
      final task = container.read(taskListProvider).requireValue.first;

      await notifier.toggleTask(task);

      final updated = container.read(taskListProvider).requireValue.first;
      expect(updated.isCompleted, true);
    });

    test('deleteTask elimina la tarea', () async {
      await container.read(taskListProvider.future);
      final notifier = container.read(taskListProvider.notifier);
      await notifier.addTask(title: 'Correr');
      final task = container.read(taskListProvider).requireValue.first;

      await notifier.deleteTask(task.id);

      expect(container.read(taskListProvider).requireValue, isEmpty);
    });
  });
}