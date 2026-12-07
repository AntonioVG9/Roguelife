import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/domain/game/game_week.dart';
import 'package:roguelife/domain/game/weekly_stats.dart';

Task completedTask({
  required TaskCategory category,
  required TaskDifficulty difficulty,
  required DateTime completedAt,
  DateTime? createdAt,
  CalendarDay? scheduledFor,
}) {
  return Task(
    id: 'task',
    title: 'Tarea',
    description: '',
    isCompleted: true,
    createdAt: createdAt ?? DateTime(2026, 1, 1),
    scheduledFor: scheduledFor ?? CalendarDay.fromDate(DateTime(2026, 1, 1)),
    difficulty: difficulty,
    category: category,
    completedAt: completedAt,
  );
}

void main() {
  final week = GameWeek.containing(DateTime(2026, 12, 2));
  final inside = DateTime(2026, 12, 2, 10);

  group('WeeklyStats.fromTasks', () {
    test('sin tareas, todas las estadísticas valen cero', () {
      final stats = WeeklyStats.fromTasks([], week);

      for (final category in TaskCategory.values) {
        expect(stats.xpOf(category), 0);
      }
      expect(stats.total, 0);
    });

    test('suma el XP de las tareas completadas, por categoría', () {
      final stats = WeeklyStats.fromTasks([
        completedTask(
          category: TaskCategory.physical,
          difficulty: TaskDifficulty.hard,
          completedAt: inside,
        ),
        completedTask(
          category: TaskCategory.physical,
          difficulty: TaskDifficulty.easy,
          completedAt: inside,
        ),
        completedTask(
          category: TaskCategory.intellect,
          difficulty: TaskDifficulty.medium,
          completedAt: inside,
        ),
      ], week);

      expect(
        stats.xpOf(TaskCategory.physical),
        TaskDifficulty.hard.xp + TaskDifficulty.easy.xp,
      );
      expect(stats.xpOf(TaskCategory.intellect), TaskDifficulty.medium.xp);
      expect(stats.xpOf(TaskCategory.spirit), 0);
    });

    test('ignora las tareas completadas fuera de la semana', () {
      final stats = WeeklyStats.fromTasks([
        completedTask(
          category: TaskCategory.spirit,
          difficulty: TaskDifficulty.hard,
          completedAt: week.start.subtract(const Duration(seconds: 1)),
        ),
        completedTask(
          category: TaskCategory.spirit,
          difficulty: TaskDifficulty.hard,
          completedAt: week.end,
        ),
      ], week);

      expect(stats.total, 0);
    });

    test('cuenta una tarea completada en el primer instante de la semana', () {
      final stats = WeeklyStats.fromTasks([
        completedTask(
          category: TaskCategory.willpower,
          difficulty: TaskDifficulty.easy,
          completedAt: week.start,
        ),
      ], week);

      expect(stats.xpOf(TaskCategory.willpower), TaskDifficulty.easy.xp);
    });

    test('ignora las tareas sin completar', () {
      final pending = Task(
        id: '1',
        title: 'Pendiente',
        description: '',
        createdAt: DateTime(2026, 12, 1),
        scheduledFor: CalendarDay.fromDate(DateTime(2026, 12, 2)),
        difficulty: TaskDifficulty.hard,
        category: TaskCategory.spirit,
      );

      final stats = WeeklyStats.fromTasks([pending], week);

      expect(stats.total, 0);
    });

    test('ignora las tareas completadas antes de existir la fecha de completado',
            () {
          final legacy = Task(
            id: '1',
            title: 'Antigua',
            description: '',
            isCompleted: true,
            createdAt: DateTime(2026, 11, 1),
            scheduledFor: CalendarDay.fromDate(DateTime(2026, 11, 1)),
            difficulty: TaskDifficulty.medium,
            category: TaskCategory.willpower,
          );

          final stats = WeeklyStats.fromTasks([legacy], week);

          expect(stats.total, 0);
        });

    test('cuenta por fecha de completado, no por fecha de creación', () {
      final stats = WeeklyStats.fromTasks([
        completedTask(
          category: TaskCategory.intellect,
          difficulty: TaskDifficulty.hard,
          createdAt: DateTime(2026, 10, 1),
          completedAt: inside,
        ),
      ], week);

      expect(stats.xpOf(TaskCategory.intellect), TaskDifficulty.hard.xp);
    });

    test('cuenta por fecha de completado, no por el día previsto', () {
      final plannedElsewhere = completedTask(
        category: TaskCategory.intellect,
        difficulty: TaskDifficulty.hard,
        scheduledFor: CalendarDay.fromDate(DateTime(2027, 1, 15)),
        completedAt: inside,
      );
      final plannedInsideButDoneOutside = completedTask(
        category: TaskCategory.spirit,
        difficulty: TaskDifficulty.hard,
        scheduledFor: CalendarDay.fromDate(DateTime(2026, 12, 2)),
        completedAt: week.end,
      );

      final stats = WeeklyStats.fromTasks(
        [plannedElsewhere, plannedInsideButDoneOutside],
        week,
      );

      expect(stats.xpOf(TaskCategory.intellect), TaskDifficulty.hard.xp);
      expect(stats.xpOf(TaskCategory.spirit), 0);
    });
  });
}