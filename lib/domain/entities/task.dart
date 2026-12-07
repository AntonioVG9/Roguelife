import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final CalendarDay scheduledFor;
  final TaskDifficulty difficulty;
  final TaskCategory category;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
    required this.scheduledFor,
    required this.difficulty,
    required this.category,
    this.completedAt,
  }) : assert(completedAt == null || isCompleted);

  Task copyWith({
    String? title,
    String? description,
    CalendarDay? scheduledFor,
    TaskDifficulty? difficulty,
    TaskCategory? category,
  }) {
    final changesXp =
        (difficulty != null && difficulty != this.difficulty) ||
            (category != null && category != this.category);
    if (isCompleted && changesXp) {
      throw StateError(
        'Una tarea completada no puede cambiar de dificultad ni de '
            'categoría: hay que reabrirla antes.',
      );
    }

    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted,
      createdAt: createdAt,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      difficulty: difficulty ?? this.difficulty,
      category: category ?? this.category,
      completedAt: completedAt,
    );
  }

  Task complete(DateTime at) {
    if (isCompleted) return this;
    return Task(
      id: id,
      title: title,
      description: description,
      isCompleted: true,
      createdAt: createdAt,
      scheduledFor: scheduledFor,
      difficulty: difficulty,
      category: category,
      completedAt: at,
    );
  }

  Task reopen() {
    return Task(
      id: id,
      title: title,
      description: description,
      isCompleted: false,
      createdAt: createdAt,
      scheduledFor: scheduledFor,
      difficulty: difficulty,
      category: category,
      completedAt: null,
    );
  }
}