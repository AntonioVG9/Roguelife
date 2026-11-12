import 'package:drift/native.dart';
import 'package:roguelife/data/database/app_database.dart';
import 'package:roguelife/data/repositories/drift_task_repository.dart';

import 'task_repository_contract.dart';

void main() {
  late AppDatabase database;

  runTaskRepositoryContractTests(
    name: 'DriftTaskRepository',
    create: () async {
      database = AppDatabase(NativeDatabase.memory());
      return DriftTaskRepository(database);
    },
    dispose: () => database.close(),
  );
}