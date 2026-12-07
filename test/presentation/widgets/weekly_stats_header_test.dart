import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/domain/game/level_scale.dart';
import 'package:roguelife/presentation/widgets/stat_bar.dart';
import 'package:roguelife/presentation/widgets/weekly_stats_header.dart';

String barText(int xp) {
  final progress = LevelScale.progressFor(xp);
  return 'Nv ${progress.level} · '
      '${progress.xpIntoLevel}/${progress.xpForNextLevel}';
}

Future<void> pumpHeader(WidgetTester tester, List<Task> tasks) async {
  final repository = InMemoryTaskRepository();
  for (final task in tasks) {
    await repository.addTask(task);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repository),
        // Miércoles 2 de diciembre de 2026.
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 2, 12)),
      ],
      child: const MaterialApp(
        home: Scaffold(body: WeeklyStatsHeader()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sin tareas muestra las cuatro barras a cero', (tester) async {
    await pumpHeader(tester, []);

    expect(find.byType(StatBar), findsNWidgets(4));
    expect(find.text(barText(0)), findsNWidgets(4));
  });

  testWidgets('una tarea completada esta semana sube solo su barra',
          (tester) async {
        final task = Task(
          id: '1',
          title: 'Correr',
          description: '',
          createdAt: DateTime(2026, 11, 1),
          scheduledFor: CalendarDay.fromDate(DateTime(2026, 12, 2)),
          difficulty: TaskDifficulty.easy,
          category: TaskCategory.physical,
        ).complete(DateTime(2026, 12, 2, 10));

        await pumpHeader(tester, [task]);

        expect(find.text(barText(TaskDifficulty.easy.xp)), findsOneWidget);
        expect(find.text(barText(0)), findsNWidgets(3));
      });
}