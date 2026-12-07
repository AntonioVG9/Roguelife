import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';
import 'package:roguelife/presentation/screens/task_form_screen.dart';

// Miércoles 2 de diciembre de 2026.
final today = CalendarDay.fromDate(DateTime(2026, 12, 2));

class FormOutcome {
  TaskFormResult? value;
}

Task buildTask({bool done = false}) {
  final task = Task(
    id: '1',
    title: 'Correr',
    description: '5 km por el parque',
    createdAt: DateTime(2026, 11, 1),
    scheduledFor: CalendarDay.fromDate(DateTime(2026, 12, 3)),
    difficulty: TaskDifficulty.easy,
    category: TaskCategory.physical,
  );
  return done ? task.complete(DateTime(2026, 12, 3, 10)) : task;
}

/// Abre el formulario desde un botón y devuelve dónde quedará su resultado.
Future<FormOutcome> openForm(
    WidgetTester tester, {
      Task? task,
      CalendarDay? initialDay,
    }) async {
  await tester.binding.setSurfaceSize(const Size(600, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final outcome = FormOutcome();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                outcome.value = await Navigator.of(context)
                    .push<TaskFormResult>(
                  MaterialPageRoute(
                    builder: (_) => TaskFormScreen(
                      today: today,
                      task: task,
                      initialDay: initialDay,
                    ),
                  ),
                );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return outcome;
}

void main() {
  FilledButton submitButton(WidgetTester tester, String label) {
    return tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));
  }

  testWidgets('al crear, Añadir se activa al tener nombre y categoría',
          (tester) async {
        await openForm(tester);
        expect(submitButton(tester, 'Añadir').onPressed, isNull);

        await tester.enterText(find.byKey(const Key('task-title')), 'Correr');
        await tester.pump();
        expect(submitButton(tester, 'Añadir').onPressed, isNull);

        await tester.tap(find.text('Fortaleza'));
        await tester.pump();
        expect(submitButton(tester, 'Añadir').onPressed, isNotNull);
      });

  testWidgets('crear sin descripción es válido y se devuelve vacía',
          (tester) async {
        final outcome = await openForm(tester);

        await tester.enterText(find.byKey(const Key('task-title')), 'Correr');
        await tester.tap(find.text('Fortaleza'));
        await tester.pump();
        await tester.tap(find.text('Añadir'));
        await tester.pumpAndSettle();

        final saved = outcome.value! as TaskFormSaved;
        expect(saved.data.title, 'Correr');
        expect(saved.data.description, '');
        expect(saved.data.category, TaskCategory.physical);
        expect(saved.data.difficulty, TaskDifficulty.medium);
        expect(saved.data.scheduledFor, today);
      });

  testWidgets('devuelve la descripción escrita', (tester) async {
    final outcome = await openForm(tester);

    await tester.enterText(find.byKey(const Key('task-title')), 'Correr');
    await tester.enterText(
      find.byKey(const Key('task-description')),
      'Con cuestas',
    );
    await tester.tap(find.text('Fortaleza'));
    await tester.pump();
    await tester.tap(find.text('Añadir'));
    await tester.pumpAndSettle();

    final saved = outcome.value! as TaskFormSaved;
    expect(saved.data.description, 'Con cuestas');
  });

  testWidgets('una tarea nueva arranca en el día inicial si se indica',
          (tester) async {
        final friday = CalendarDay.fromDate(DateTime(2026, 12, 4));

        await openForm(tester, initialDay: friday);

        expect(find.text(friday.label), findsOneWidget);
      });

  testWidgets('al crear no hay botón de eliminar', (tester) async {
    await openForm(tester);

    expect(find.byTooltip('Eliminar tarea'), findsNothing);
  });

  testWidgets('al editar, el formulario arranca con los datos de la tarea',
          (tester) async {
        await openForm(tester, task: buildTask());

        expect(find.text('Editar tarea'), findsOneWidget);
        expect(
          tester.widget<TextField>(find.byKey(const Key('task-title'))).controller!.text,
          'Correr',
        );
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('task-description')))
              .controller!
              .text,
          '5 km por el parque',
        );
        expect(submitButton(tester, 'Guardar').onPressed, isNotNull);
      });

  testWidgets('al editar, Guardar devuelve los cambios', (tester) async {
    final outcome = await openForm(tester, task: buildTask());

    await tester.enterText(find.byKey(const Key('task-title')), 'Correr más');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    final saved = outcome.value! as TaskFormSaved;
    expect(saved.data.title, 'Correr más');
    expect(saved.data.description, '5 km por el parque');
  });

  testWidgets('eliminar pide confirmación y solo borra si se acepta',
          (tester) async {
        final outcome = await openForm(tester, task: buildTask());

        await tester.tap(find.byTooltip('Eliminar tarea'));
        await tester.pumpAndSettle();
        expect(find.text('¿Eliminar tarea?'), findsOneWidget);

        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect(outcome.value, isNull);

        await tester.tap(find.byTooltip('Eliminar tarea'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Eliminar'));
        await tester.pumpAndSettle();

        expect(outcome.value, isA<TaskFormDeleted>());
      });

  testWidgets('en una tarea pendiente se puede cambiar la dificultad',
          (tester) async {
        await openForm(tester, task: buildTask());

        final selector = tester.widget<SegmentedButton<TaskDifficulty>>(
          find.byType(SegmentedButton<TaskDifficulty>),
        );

        expect(selector.onSelectionChanged, isNotNull);
      });

  testWidgets('en una tarea completada, dificultad y categoría están bloqueadas',
          (tester) async {
        await openForm(tester, task: buildTask(done: true));

        final selector = tester.widget<SegmentedButton<TaskDifficulty>>(
          find.byType(SegmentedButton<TaskDifficulty>),
        );

        expect(selector.onSelectionChanged, isNull);
        expect(find.textContaining('Márcala como pendiente'), findsOneWidget);
      });
}