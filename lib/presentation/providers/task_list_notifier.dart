import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/domain/repositories/task_repository.dart';

class TaskListNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() {
    return ref.watch(taskRepositoryProvider).getTasks();
  }

  Future<void> addTask({
    required String title,
    required CalendarDay scheduledFor,
    required TaskDifficulty difficulty,
    required TaskCategory category,
    String description = '',
  }) {
    final task = Task(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: ref.read(clockProvider)(),
      scheduledFor: scheduledFor,
      difficulty: difficulty,
      category: category,
    );
    return _change((repository) => repository.addTask(task));
  }

  Future<void> updateTask(Task task) {
    return _change((repository) => repository.updateTask(task));
  }

  Future<void> toggleTask(Task task) {
    final updated = task.isCompleted
        ? task.reopen()
        : task.complete(ref.read(clockProvider)());
    return updateTask(updated);
  }

  Future<void> deleteTask(String id) {
    return _change((repository) => repository.deleteTask(id));
  }

  /// Aplica un cambio al repositorio y recarga la lista desde él.
  ///
  /// El repositorio se lee antes de esperar nada: después de un `await`
  /// el notifier podría haberse descartado.
  Future<void> _change(
    Future<void> Function(TaskRepository repository) change,
  ) async {
    final repository = ref.read(taskRepositoryProvider);
    await change(repository);
    state = AsyncData(await repository.getTasks());
  }
}

final taskListProvider =
AsyncNotifierProvider<TaskListNotifier, List<Task>>(TaskListNotifier.new);
