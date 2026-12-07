import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';
import 'package:roguelife/presentation/widgets/day_card.dart';

Task buildTask(String id, {bool completed = false}) {
  final task = Task(
    id: id,
    title: 'Tarea $id',
    description: '',
    createdAt: DateTime(2026, 11, 1),
    scheduledFor: CalendarDay.fromDate(DateTime(2026, 12, 1)),
    difficulty: TaskDifficulty.easy,
    category: TaskCategory.physical,
  );
  return completed ? task.complete(DateTime(2026, 12, 1, 10)) : task;
}

Future<void> pumpCard(
    WidgetTester tester, {
      List<Task> tasks = const [],
      bool isToday = false,
      VoidCallback? onTap,
    }) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 120,
            height: 130,
            child: DayCard(
              // Martes 1 de diciembre de 2026.
              day: CalendarDay.fromDate(DateTime(2026, 12, 1)),
              tasks: tasks,
              isToday: isToday,
              onTap: onTap,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('muestra el nombre del día en mayúsculas', (tester) async {
    await pumpCard(tester);

    expect(find.text('MARTES'), findsOneWidget);
  });

  testWidgets('cuenta las tareas completadas sobre el total', (tester) async {
    await pumpCard(tester, tasks: [
      buildTask('a', completed: true),
      buildTask('b'),
      buildTask('c'),
    ]);

    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('un día sin tareas no muestra contador', (tester) async {
    await pumpCard(tester);

    expect(find.textContaining('/'), findsNothing);
  });

  testWidgets('avisa cuando se pulsa', (tester) async {
    var taps = 0;
    await pumpCard(tester, onTap: () => taps++);

    await tester.tap(find.byType(DayCard));

    expect(taps, 1);
  });

  testWidgets('el día de hoy se distingue con un borde', (tester) async {
    RoundedRectangleBorder shapeOfCard() {
      final material = tester.widget<Material>(
        find
            .descendant(
          of: find.byType(DayCard),
          matching: find.byType(Material),
        )
            .first,
      );
      return material.shape! as RoundedRectangleBorder;
    }

    await pumpCard(tester, isToday: true);
    expect(shapeOfCard().side.width, 2);
    expect(shapeOfCard().side.color, AppColors.primary);

    await pumpCard(tester, isToday: false);
    expect(shapeOfCard().side.width, 0);
  });
}