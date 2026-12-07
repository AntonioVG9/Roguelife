import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/game/level_scale.dart';
import 'package:roguelife/presentation/widgets/stat_bar.dart';

void main() {
  const progress = LevelProgress(level: 3, xpIntoLevel: 7, xpForNextLevel: 79);

  Future<void> pumpBar(WidgetTester tester) {
    return tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatBar(category: TaskCategory.physical, progress: progress),
        ),
      ),
    );
  }

  testWidgets('muestra el nivel y el XP de la estadística', (tester) async {
    await pumpBar(tester);

    expect(find.text('Nv 3 · 7/79'), findsOneWidget);
  });

  testWidgets('la barra se llena según la fracción del nivel', (tester) async {
    await pumpBar(tester);

    final indicator = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );

    expect(indicator.value, progress.fraction);
  });
}