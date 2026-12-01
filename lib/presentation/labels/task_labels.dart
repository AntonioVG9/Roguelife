import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';

extension TaskCategoryLabels on TaskCategory {
  String get label => switch (this) {
    TaskCategory.physical => 'Fortaleza',
    TaskCategory.intellect => 'Saber',
    TaskCategory.willpower => 'Temple',
    TaskCategory.spirit => 'Alma',
  };

  String get description => switch (this) {
    TaskCategory.physical => 'Cuerpo y salud',
    TaskCategory.intellect => 'Pensar y aprender',
    TaskCategory.willpower => 'Obligaciones y disciplina',
    TaskCategory.spirit => 'Lo que te recarga',
  };
}

extension TaskDifficultyLabels on TaskDifficulty {
  String get label => switch (this) {
    TaskDifficulty.easy => 'Fácil',
    TaskDifficulty.medium => 'Media',
    TaskDifficulty.hard => 'Difícil',
  };
}