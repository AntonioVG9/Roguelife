import 'package:drift/drift.dart';
import 'package:roguelife/data/database/app_database.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/repositories/task_repository.dart';

class DriftTaskRepository implements TaskRepository {
  DriftTaskRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Task>> getTasks() async {
    final query = _db.select(_db.tasks)
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    final rows = await query.get();
    return List.unmodifiable(rows.map(_toEntity));
  }

  @override
  Future<Task?> getTaskById(String id) async {
    final query = _db.select(_db.tasks)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<void> addTask(Task task) async {
    await _db.into(_db.tasks).insert(_toCompanion(task));
  }

  @override
  Future<void> updateTask(Task task) async {
    final query = _db.update(_db.tasks)..where((t) => t.id.equals(task.id));
    final updatedRows = await query.write(_toCompanion(task));
    if (updatedRows == 0) {
      throw StateError('No existe ninguna tarea con id ${task.id}');
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
  }

  Task _toEntity(TaskRow row) {
    return Task(
      id: row.id,
      title: row.title,
      description: row.description,
      isCompleted: row.isCompleted,
      createdAt: row.createdAt,
      scheduledFor: CalendarDay.parse(row.scheduledFor),
      difficulty: TaskDifficulty.values.byName(row.difficulty),
      category: TaskCategory.values.byName(row.category),
      completedAt: row.completedAt,
    );
  }

  TasksCompanion _toCompanion(Task task) {
    return TasksCompanion(
      id: Value(task.id),
      title: Value(task.title),
      description: Value(task.description),
      isCompleted: Value(task.isCompleted),
      createdAt: Value(task.createdAt),
      scheduledFor: Value(task.scheduledFor.toIso()),
      difficulty: Value(task.difficulty.name),
      category: Value(task.category.name),
      completedAt: Value(task.completedAt),
    );
  }
}