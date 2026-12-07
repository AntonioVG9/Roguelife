import 'package:flutter/material.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';

extension TaskCategoryStyle on TaskCategory {
  Color get color => switch (this) {
    TaskCategory.physical => AppColors.physical,
    TaskCategory.intellect => AppColors.intellect,
    TaskCategory.willpower => AppColors.willpower,
    TaskCategory.spirit => AppColors.spirit,
  };

  // Provisionales: se sustituirán por las ilustraciones propias.
  IconData get icon => switch (this) {
    TaskCategory.physical => Icons.fitness_center,
    TaskCategory.intellect => Icons.menu_book,
    TaskCategory.willpower => Icons.home_outlined,
    TaskCategory.spirit => Icons.battery_charging_full,
  };
}