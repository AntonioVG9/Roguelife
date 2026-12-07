import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/widgets/boss_card.dart';
import 'package:roguelife/presentation/widgets/day_card.dart';
import 'package:roguelife/presentation/widgets/week_view.dart';

Task buildTask(String id, DateTime scheduledOn, {bool completed = false}) {
  final task = Task(
    id: id,
    title: 'Tarea $id',
    description: '',
    createdAt: DateTime(2026, 11, 1),
    scheduledFor: CalendarDay.fromDate(scheduledOn),
    difficulty: TaskDifficulty.easy,
    category: TaskCategory.physical,
  );
  return completed ? task.complete(DateTime(2026, 12, 1, 10)) : task;
}

Future<void> pumpWeek(
    WidgetTester tester,
    List<Task> tasks, {
      void Function(CalendarDay day)? onDayTap,
    }) async {
  final repository = InMemoryTaskRepository();
  for (final task in tasks) {
    await repository.addTask(task);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repository),
        // Miércoles 2 de diciembre de 2026: la semana va del 30/11 al 6/12.
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 2, 12)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: WeekView(onDayTap: onDayTap ?? (_) {}),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra siete tarjetas de día y la del jefe', (tester) async {
    await pumpWeek(tester, []);

    expect(find.byType(DayCard), findsNWidgets(7));
    expect(find.byType(BossCard), findsOneWidget);
  });

  testWidgets('el jefe indica los días que quedan de semana', (tester) async {
    await pumpWeek(tester, []);

    // Miércoles: quedan miércoles, jueves, viernes, sábado y domingo.
    expect(find.text('Quedan 5 días'), findsOneWidget);
  });

  testWidgets('cada tarjeta recibe las tareas de su día', (tester) async {
    await pumpWeek(tester, [
      buildTask('a', DateTime(2026, 12, 1), completed: true),
      buildTask('b', DateTime(2026, 12, 1)),
    ]);

    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('pulsar una tarjeta avisa con su día', (tester) async {
    CalendarDay? tapped;
    await pumpWeek(tester, [], onDayTap: (day) => tapped = day);

    await tester.tap(find.text('MARTES'));

    expect(tapped, CalendarDay.fromDate(DateTime(2026, 12, 1)));
  });
}