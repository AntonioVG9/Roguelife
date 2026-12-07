import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/core/providers.dart';
import 'package:roguelife/data/repositories/in_memory_task_repository.dart';
import 'package:roguelife/presentation/screens/day_screen.dart';
import 'package:roguelife/presentation/screens/week_screen.dart';

Future<void> pumpWeekScreen(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(600, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        taskRepositoryProvider.overrideWithValue(InMemoryTaskRepository()),
        // Miércoles 2 de diciembre de 2026.
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 2, 12)),
      ],
      child: const MaterialApp(home: WeekScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('crear una tarea con el botón + la añade a su día', (tester) async {
    await pumpWeekScreen(tester);
    expect(find.text('0/1'), findsNothing);

    await tester.tap(find.byTooltip('Añadir tarea'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task-title')), 'Correr');
    await tester.tap(find.text('Fortaleza'));
    await tester.pump();
    await tester.tap(find.text('Añadir'));
    await tester.pumpAndSettle();

    // Una tarea, sin completar, en el día de hoy.
    expect(find.text('0/1'), findsOneWidget);
  });

  testWidgets('pulsar un día abre su vista de día', (tester) async {
    await pumpWeekScreen(tester);

    await tester.tap(find.text('MIÉRCOLES'));
    await tester.pumpAndSettle();

    expect(find.byType(DayScreen), findsOneWidget);
  });

  testWidgets('perfil y calendario avisan de que llegarán más adelante',
          (tester) async {
        await pumpWeekScreen(tester);

        await tester.tap(find.byTooltip('Perfil'));
        await tester.pump();
        expect(find.text('Próximamente'), findsOneWidget);

        await tester.tap(find.byTooltip('Calendario'));
        await tester.pump();
        expect(find.text('Próximamente'), findsOneWidget);
      });
}