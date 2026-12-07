import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/data/database/app_database.dart';
import 'package:roguelife/data/repositories/drift_task_repository.dart';
import 'package:roguelife/domain/repositories/task_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return DriftTaskRepository(ref.watch(appDatabaseProvider));
});

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);