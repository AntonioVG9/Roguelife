import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';

class TaskListNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() {
    return ref.watch(taskRepositoryProvider).getTasks();
  }

  // Los valores por defecto son provisionales: desaparecen cuando la
  // pantalla pida dificultad y categoría al crear la tarea.
  Future<void> addTask({
    required String title,
    String description = '',
    TaskDifficulty difficulty = TaskDifficulty.medium,
    TaskCategory category = TaskCategory.willpower,
  }) async {
    final repository = ref.read(taskRepositoryProvider);
    final task = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      difficulty: difficulty,
      category: category,
    );
    await repository.addTask(task);
    state = AsyncData(await repository.getTasks());
  }

  Future<void> toggleTask(Task task) async {
    final repository = ref.read(taskRepositoryProvider);
    final updated =
    task.isCompleted ? task.reopen() : task.complete(DateTime.now());
    await repository.updateTask(updated);
    state = AsyncData(await repository.getTasks());
  }

  Future<void> deleteTask(String id) async {
    final repository = ref.read(taskRepositoryProvider);
    await repository.deleteTask(id);
    state = AsyncData(await repository.getTasks());
  }
}

final taskListProvider =
AsyncNotifierProvider<TaskListNotifier, List<Task>>(TaskListNotifier.new);