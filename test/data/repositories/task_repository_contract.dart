import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/repositories/task_repository.dart';

Task buildTask({String id = '1', String title = 'Estudiar Flutter'}) {
  return Task(
    id: id,
    title: title,
    description: 'Descripción de prueba',
    createdAt: DateTime(2026, 1, 1),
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
      );

      await repository.addTask(task);

      final saved = await repository.getTaskById('abc');
      expect(saved, isNotNull);
      expect(saved!.title, 'Correr');
      expect(saved.description, '5 km por el parque');
      expect(saved.isCompleted, true);
      expect(saved.createdAt, DateTime(2026, 3, 15, 10, 30));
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

      await repository.updateTask(original.copyWith(isCompleted: true));

      final tasks = await repository.getTasks();
      expect(tasks, hasLength(1));
      expect(tasks.first.isCompleted, true);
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