import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';

Task buildTask() {
  return Task(
    id: '1',
    title: 'Estudiar Flutter',
    description: 'Repasar widgets básicos',
    createdAt: DateTime(2026, 1, 1),
    scheduledFor: CalendarDay.fromDate(DateTime(2026, 1, 1)),
    difficulty: TaskDifficulty.medium,
    category: TaskCategory.intellect,
  );
}

void main() {
  group('Task', () {
    test('se crea correctamente con los valores proporcionados', () {
      final task = buildTask();

      expect(task.title, 'Estudiar Flutter');
      expect(task.description, 'Repasar widgets básicos');
      expect(task.scheduledFor, CalendarDay.fromDate(DateTime(2026, 1, 1)));
      expect(task.difficulty, TaskDifficulty.medium);
      expect(task.category, TaskCategory.intellect);
      expect(task.isCompleted, false);
      expect(task.completedAt, isNull);
    });

    test('copyWith actualiza solo los campos indicados', () {
      final original = buildTask();

      final changed = original.copyWith(difficulty: TaskDifficulty.hard);

      expect(changed.difficulty, TaskDifficulty.hard);
      expect(changed.title, original.title);
      expect(changed.category, original.category);
      expect(changed.scheduledFor, original.scheduledFor);
      expect(changed.id, original.id);
    });

    test('copyWith permite reprogramar la tarea a otro día', () {
      final original = buildTask();
      final newDay = CalendarDay.fromDate(DateTime(2026, 1, 9));

      final moved = original.copyWith(scheduledFor: newDay);

      expect(moved.scheduledFor, newDay);
      expect(moved.title, original.title);
      expect(original.scheduledFor, CalendarDay.fromDate(DateTime(2026, 1, 1)));
    });

    test('complete marca la tarea como completada y guarda cuándo', () {
      final original = buildTask();
      final at = DateTime(2026, 1, 2, 10, 0);

      final completed = original.complete(at);

      expect(completed.isCompleted, true);
      expect(completed.completedAt, at);
      expect(original.isCompleted, false);
    });

    test('complete no cambia la fecha si la tarea ya estaba completada', () {
      final first = DateTime(2026, 1, 2, 10, 0);
      final completed = buildTask().complete(first);

      final again = completed.complete(DateTime(2026, 1, 5, 18, 0));

      expect(again.completedAt, first);
    });

    test('completar o reabrir no mueve la tarea de su día previsto', () {
      final original = buildTask();

      final completed = original.complete(DateTime(2026, 1, 3, 10, 0));
      final reopened = completed.reopen();

      expect(completed.scheduledFor, original.scheduledFor);
      expect(reopened.scheduledFor, original.scheduledFor);
    });

    test('reopen quita el estado de completada y la fecha', () {
      final completed = buildTask().complete(DateTime(2026, 1, 2, 10, 0));

      final reopened = completed.reopen();

      expect(reopened.isCompleted, false);
      expect(reopened.completedAt, isNull);
    });

    test('no admite fecha de completado en una tarea sin completar', () {
      expect(
            () => Task(
          id: '1',
          title: 'Imposible',
          description: '',
          createdAt: DateTime(2026, 1, 1),
          scheduledFor: CalendarDay.fromDate(DateTime(2026, 1, 1)),
          difficulty: TaskDifficulty.easy,
          category: TaskCategory.spirit,
          completedAt: DateTime(2026, 1, 2),
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('una tarea completada admite cambiar título, descripción y día', () {
      final completed = buildTask().complete(DateTime(2026, 1, 2, 10, 0));
      final newDay = CalendarDay.fromDate(DateTime(2026, 1, 9));

      final edited = completed.copyWith(
        title: 'Otro título',
        description: 'Otra descripción',
        scheduledFor: newDay,
      );

      expect(edited.title, 'Otro título');
      expect(edited.description, 'Otra descripción');
      expect(edited.scheduledFor, newDay);
      expect(edited.isCompleted, true);
      expect(edited.completedAt, completed.completedAt);
    });

    test('una tarea completada no puede cambiar de dificultad ni de categoría',
            () {
          final completed = buildTask().complete(DateTime(2026, 1, 2, 10, 0));

          expect(
                () => completed.copyWith(difficulty: TaskDifficulty.hard),
            throwsStateError,
          );
          expect(
                () => completed.copyWith(category: TaskCategory.physical),
            throwsStateError,
          );
        });

    test('una tarea completada acepta repetir la misma dificultad y categoría',
            () {
          final completed = buildTask().complete(DateTime(2026, 1, 2, 10, 0));

          final same = completed.copyWith(
            difficulty: completed.difficulty,
            category: completed.category,
          );

          expect(same.difficulty, completed.difficulty);
          expect(same.category, completed.category);
        });





  });
}