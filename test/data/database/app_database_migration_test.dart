import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/data/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('guarda y recupera dificultad, categoría y fecha de completado', () async {
    final completedAt = DateTime(2026, 11, 20, 18, 30);

    await database.into(database.tasks).insert(
      TasksCompanion.insert(
        id: '1',
        title: 'Entrenar',
        createdAt: DateTime(2026, 11, 20),
        difficulty: const Value('hard'),
        category: const Value('physical'),
        isCompleted: const Value(true),
        completedAt: Value(completedAt),
      ),
    );

    final row = await database.select(database.tasks).getSingle();

    expect(row.difficulty, 'hard');
    expect(row.category, 'physical');
    expect(row.completedAt, completedAt);
  });

  test('una base nueva usa los valores por defecto si no se indican', () async {
    await database.into(database.tasks).insert(
      TasksCompanion.insert(
        id: '1',
        title: 'Sin datos nuevos',
        createdAt: DateTime(2026, 11, 20),
      ),
    );

    final row = await database.select(database.tasks).getSingle();

    expect(row.difficulty, 'medium');
    expect(row.category, 'willpower');
    expect(row.completedAt, isNull);
  });

  test('al migrar de la v2, las tareas antiguas se planifican para el día '
      'en que se crearon', () async {
    final createdAt = DateTime(2026, 11, 20, 18, 30);
    final createdSeconds = createdAt.millisecondsSinceEpoch ~/ 1000;

    // Una base tal y como era en la versión 2, con una tarea ya guardada.
    final legacy = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE tasks (
              id TEXT NOT NULL,
              title TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '',
              is_completed INTEGER NOT NULL DEFAULT 0 CHECK (is_completed IN (0, 1)),
              created_at INTEGER NOT NULL,
              difficulty TEXT NOT NULL DEFAULT 'medium',
              category TEXT NOT NULL DEFAULT 'willpower',
              completed_at INTEGER NULL,
              PRIMARY KEY (id)
            )
          ''');
          rawDb.execute(
            'INSERT INTO tasks (id, title, created_at) VALUES (?, ?, ?)',
            ['1', 'Tarea antigua', createdSeconds],
          );
          rawDb.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(legacy.close);

    final row = await legacy.select(legacy.tasks).getSingle();

    expect(row.title, 'Tarea antigua');
    expect(row.scheduledFor, '2026-11-20');
  });
}