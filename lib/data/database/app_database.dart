import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:roguelife/data/database/tables/tasks_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Tasks])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'roguelife'));

@override
int get schemaVersion => 3;

@override
MigrationStrategy get migration => MigrationStrategy(
onCreate: (migrator) => migrator.createAll(),
onUpgrade: (migrator, from, to) async {
if (from < 2) {
await migrator.addColumn(tasks, tasks.difficulty);
await migrator.addColumn(tasks, tasks.category);
await migrator.addColumn(tasks, tasks.completedAt);
}
if (from < 3) {
await migrator.addColumn(tasks, tasks.scheduledFor);
// Las tareas antiguas se planifican para el día en que se crearon.
await customStatement(
"UPDATE tasks SET scheduled_for = "
"strftime('%Y-%m-%d', created_at, 'unixepoch', 'localtime')",
);
}
},
);}