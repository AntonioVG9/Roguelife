import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final TaskDifficulty difficulty;
  final TaskCategory category;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
    required this.difficulty,
    required this.category,
    this.completedAt,
  }) : assert(completedAt == null || isCompleted);

  Task copyWith({
    String? title,
    String? description,
    TaskDifficulty? difficulty,
    TaskCategory? category,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted,
      createdAt: createdAt,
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
      difficulty: difficulty,
      category: category,
      completedAt: null,
    );
  }
}