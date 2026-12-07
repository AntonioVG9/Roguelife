import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/domain/repositories/task_repository.dart';

Task buildTask({String id = '1', String title = 'Estudiar Flutter'}) {
  return Task(
    id: id,
    title: title,
    description: 'Descripción de prueba',
    createdAt: DateTime(2026, 1, 1),
    scheduledFor: CalendarDay.fromDate(DateTime(2026, 1, 1)),
    difficulty: TaskDifficulty.medium,
    category: TaskCategory.intellect,
  );
}

void runTaskRepositoryContractTests({
  required String name,
  required Future<TaskRepository> Function() create,
  required Future<void> Function() dispose,
}) {
  group(name, () {
    late TaskRepository repository;

    setUp(() async {
      repository = await create();
    });

    tearDown(() async {
      await dispose();
    });

    test('empieza sin ninguna tarea', () async {
      final tasks = await repository.getTasks();

      expect(tasks, isEmpty);
    });

    test('addTask guarda la tarea', () async {
      await repository.addTask(buildTask());

      final tasks = await repository.getTasks();
      expect(tasks, hasLength(1));
      expect(tasks.first.title, 'Estudiar Flutter');
    });

    test('guarda y recupera todos los campos de la tarea', () async {
      final task = Task(
        id: 'abc',
        title: 'Correr',
        description: '5 km por el parque',
        isCompleted: true,
        createdAt: DateTime(2026, 3, 15, 10, 30),
        scheduledFor: CalendarDay.fromDate(DateTime(2026, 3, 17)),
        difficulty: TaskDifficulty.hard,
        category: TaskCategory.physical,
        completedAt: DateTime(2026, 3, 16, 8, 0),
      );

      await repository.addTask(task);

      final saved = await repository.getTaskById('abc');
      expect(saved, isNotNull);
      expect(saved!.title, 'Correr');
      expect(saved.description, '5 km por el parque');
      expect(saved.isCompleted, true);
      expect(saved.createdAt, DateTime(2026, 3, 15, 10, 30));
      expect(saved.scheduledFor, CalendarDay.fromDate(DateTime(2026, 3, 17)));
      expect(saved.difficulty, TaskDifficulty.hard);
      expect(saved.category, TaskCategory.physical);
      expect(saved.completedAt, DateTime(2026, 3, 16, 8, 0));
    });

    test('guarda y recupera cada dificultad y cada categoría', () async {
      var index = 0;
      for (final difficulty in TaskDifficulty.values) {
        for (final category in TaskCategory.values) {
          final id = 'task-${index++}';
          await repository.addTask(
            Task(
              id: id,
              title: 'Tarea $id',
              description: '',
              createdAt: DateTime(2026, 1, 1),
              scheduledFor: CalendarDay.fromDate(DateTime(2026, 1, 1)),
              difficulty: difficulty,
              category: category,
            ),
          );

          final saved = await repository.getTaskById(id);

          expect(saved?.difficulty, difficulty);
          expect(saved?.category, category);
        }
      }
    });

    test('getTaskById devuelve la tarea si existe', () async {
      await repository.addTask(buildTask(id: '1'));
      await repository.addTask(buildTask(id: '2', title: 'Correr'));

      final task = await repository.getTaskById('2');

      expect(task?.title, 'Correr');
    });

    test('getTaskById devuelve null si no existe', () async {
      final task = await repository.getTaskById('no-existe');

      expect(task, isNull);
    });

    test('updateTask reemplaza la tarea existente', () async {
      final original = buildTask();
      await repository.addTask(original);

      await repository.updateTask(original.complete(DateTime(2026, 1, 2)));

      final tasks = await repository.getTasks();
      expect(tasks, hasLength(1));
      expect(tasks.first.isCompleted, true);
      expect(tasks.first.completedAt, DateTime(2026, 1, 2));
    });

    test('updateTask guarda el cambio de día previsto', () async {
      final original = buildTask();
      await repository.addTask(original);
      final newDay = CalendarDay.fromDate(DateTime(2026, 1, 9));

      await repository.updateTask(original.copyWith(scheduledFor: newDay));

      final saved = await repository.getTaskById('1');
      expect(saved!.scheduledFor, newDay);
    });

    test('updateTask puede volver a dejar la tarea sin completar', () async {
      final completed = buildTask().complete(DateTime(2026, 1, 2, 9, 0));
      await repository.addTask(completed);

      await repository.updateTask(completed.reopen());

      final saved = await repository.getTaskById('1');
      expect(saved!.isCompleted, false);
      expect(saved.completedAt, isNull);
    });

    test('updateTask lanza un error si la tarea no existe', () async {
      await expectLater(
        repository.updateTask(buildTask(id: 'no-existe')),
        throwsA(isA<StateError>()),
      );
    });

    test('deleteTask elimina la tarea', () async {
      await repository.addTask(buildTask());

      await repository.deleteTask('1');

      final tasks = await repository.getTasks();
      expect(tasks, isEmpty);
    });

    test('deleteTask no falla si la tarea no existe', () async {
      await repository.deleteTask('no-existe');

      final tasks = await repository.getTasks();
      expect(tasks, isEmpty);
    });

    test('getTasks devuelve una lista que no se puede modificar', () async {
      await repository.addTask(buildTask());

      final tasks = await repository.getTasks();

      expect(() => tasks.add(buildTask(id: '2')), throwsUnsupportedError);
    });
  });
}