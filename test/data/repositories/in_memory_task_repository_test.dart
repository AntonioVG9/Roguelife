import 'package:roguelife/data/repositories/in_memory_task_repository.dart';

import 'task_repository_contract.dart';

void main() {
  runTaskRepositoryContractTests(
    name: 'InMemoryTaskRepository',
    create: () async => InMemoryTaskRepository(),
    dispose: () async {},
  );
}