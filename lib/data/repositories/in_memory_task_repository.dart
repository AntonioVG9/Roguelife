import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/repositories/task_repository.dart';

class InMemoryTaskRepository implements TaskRepository{
  final List<Task> _tasks = [];



@override
Future<List<Task>> getTasks() async {
  return List.unmodifiable(_tasks);
}

@override
Future<Task?> getTaskById(String id) async {
  for (final task in _tasks) {
    if (task.id == id) return task;
  }
  return null;
}



@override
Future<void> addTask(Task task) async {
  _tasks.add(task);
}

@override
Future<void> updateTask(Task task) async {
  final index = _tasks.indexWhere((t) => t.id == task.id);
  if (index == -1) {
    throw StateError('No existe ninguna tarea con id ${task.id}');
  }
  _tasks[index] = task;
}

@override
Future<void> deleteTask(String id) async {
  _tasks.removeWhere((t) => t.id == id);
}
}