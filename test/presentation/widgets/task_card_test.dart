import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/widgets/task_card.dart';

Task buildTask({String description = '5 km por el parque', bool done = false}) {
  final task = Task(
    id: '1',
    title: 'Correr',
    description: description,
    createdAt: DateTime(2026, 11, 1),
    scheduledFor: CalendarDay.fromDate(DateTime(2026, 12, 1)),
    difficulty: TaskDifficulty.easy,
    category: TaskCategory.physical,
  );
  return done ? task.complete(DateTime(2026, 12, 1, 10)) : task;
}

Future<void> pumpCard(
    WidgetTester tester,
    Task task, {
      VoidCallback? onToggle,
      VoidCallback? onTap,
    }) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TaskCard(
          task: task,
          onToggle: onToggle ?? () {},
          onTap: onTap,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('muestra título, descripción, categoría y XP', (tester) async {
    await pumpCard(tester, buildTask());

    expect(find.text('Correr'), findsOneWidget);
    expect(find.text('5 km por el parque'), findsOneWidget);
    expect(find.text('Fortaleza'), findsOneWidget);
    expect(find.text('+${TaskDifficulty.easy.xp}'), findsOneWidget);
  });

  testWidgets('sin descripción no se muestra ese texto', (tester) async {
    await pumpCard(tester, buildTask(description: ''));

    // Título, categoría y XP.
    expect(find.byType(Text), findsNWidgets(3));
  });

  testWidgets(
      'el rombo está vacío si la tarea está pendiente y lleno si está hecha',
          (tester) async {
        await pumpCard(tester, buildTask());
        expect(find.byIcon(Icons.diamond_outlined), findsOneWidget);
        expect(find.byIcon(Icons.diamond), findsNothing);

        await pumpCard(tester, buildTask(done: true));
        expect(find.byIcon(Icons.diamond), findsOneWidget);
        expect(find.byIcon(Icons.diamond_outlined), findsNothing);
      });

  testWidgets('una tarea hecha tiene el título tachado', (tester) async {
    await pumpCard(tester, buildTask(done: true));

    final title = tester.widget<Text>(find.text('Correr'));

    expect(title.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('pulsar el rombo avisa para cambiar el estado', (tester) async {
    var toggles = 0;
    await pumpCard(tester, buildTask(), onToggle: () => toggles++);

    await tester.tap(find.byType(IconButton));

    expect(toggles, 1);
  });

  testWidgets('pulsar la tarjeta avisa para editarla', (tester) async {
    var taps = 0;
    await pumpCard(tester, buildTask(), onTap: () => taps++);

    await tester.tap(find.text('Correr'));

    expect(taps, 1);
  });
}