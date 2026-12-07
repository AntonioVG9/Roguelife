import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';
import 'package:roguelife/presentation/screens/day_screen.dart';

// Jueves 3 de diciembre de 2026.
final thursday = CalendarDay.fromDate(DateTime(2026, 12, 3));

Task buildTask(String title, DateTime scheduledOn) {
  return Task(
    id: title,
    title: title,
    description: '',
    createdAt: DateTime(2026, 11, 1),
    scheduledFor: CalendarDay.fromDate(scheduledOn),
    difficulty: TaskDifficulty.easy,
    category: TaskCategory.physical,
  );
}

Future<void> pumpDay(WidgetTester tester, List<Task> tasks) async {
  await tester.binding.setSurfaceSize(const Size(600, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));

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
      child: MaterialApp(home: DayScreen(day: thursday)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra el nombre del día y solo las tareas de ese día',
          (tester) async {
        await pumpDay(tester, [
          buildTask('Correr', DateTime(2026, 12, 3)),
          buildTask('Leer', DateTime(2026, 12, 3)),
          buildTask('Otra', DateTime(2026, 12, 4)),
        ]);

        expect(find.text('JUEVES'), findsOneWidget);
        expect(find.text('Correr'), findsOneWidget);
        expect(find.text('Leer'), findsOneWidget);
        expect(find.text('Otra'), findsNothing);
      });

  testWidgets('un día sin tareas muestra un mensaje', (tester) async {
    await pumpDay(tester, []);

    expect(find.text('No hay tareas para este día'), findsOneWidget);
  });

  testWidgets('pulsar el rombo completa la tarea', (tester) async {
    await pumpDay(tester, [buildTask('Correr', DateTime(2026, 12, 3))]);
    expect(find.byIcon(Icons.diamond_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.diamond_outlined));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.diamond), findsOneWidget);
    expect(find.byIcon(Icons.diamond_outlined), findsNothing);
  });

  testWidgets('pulsar una tarea la edita y guarda los cambios', (tester) async {
    await pumpDay(tester, [buildTask('Correr', DateTime(2026, 12, 3))]);

    await tester.tap(find.text('Correr'));
    await tester.pumpAndSettle();
    expect(find.text('Editar tarea'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('task-title')), 'Correr más');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Correr más'), findsOneWidget);
    expect(find.text('Correr'), findsNothing);
  });

  testWidgets('eliminar desde el formulario quita la tarea del día',
          (tester) async {
        await pumpDay(tester, [buildTask('Correr', DateTime(2026, 12, 3))]);

        await tester.tap(find.text('Correr'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Eliminar tarea'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Eliminar'));
        await tester.pumpAndSettle();

        expect(find.text('Correr'), findsNothing);
        expect(find.text('No hay tareas para este día'), findsOneWidget);
      });

  testWidgets('el botón + abre el formulario con el día de la pantalla',
          (tester) async {
        await pumpDay(tester, []);

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        expect(find.text('Nueva tarea'), findsOneWidget);
        expect(find.text(thursday.label), findsOneWidget);
      });
}