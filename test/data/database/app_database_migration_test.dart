import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/data/database/app_database.dart';

void main() {
  test('migrar de la versión 1 a la 2 conserva las tareas y rellena los valores por defecto',
          () async {
        final database = AppDatabase(
          NativeDatabase.memory(
            setup: (rawDb) {
              rawDb.execute('''
            CREATE TABLE tasks (
              id TEXT NOT NULL,
              title TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '',
              is_completed INTEGER NOT NULL DEFAULT 0,
              created_at INTEGER NOT NULL,
              PRIMARY KEY (id)
            );
          ''');
              rawDb.execute(
                "INSERT INTO tasks (id, title, description, is_completed, created_at) "
                    "VALUES ('old-1', 'Tarea antigua', 'Creada con la versión 1', 1, 1767225600);",
              );
              rawDb.execute('PRAGMA user_version = 1;');
            },
          ),
        );
        addTearDown(database.close);

        final rows = await database.select(database.tasks).get();

        expect(rows, hasLength(1));
        final row = rows.single;
        expect(row.title, 'Tarea antigua');
        expect(row.isCompleted, true);
        expect(row.difficulty, 'medium');
        expect(row.category, 'willpower');
        expect(row.completedAt, isNull);
      });
}