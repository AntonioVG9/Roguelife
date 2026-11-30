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
}