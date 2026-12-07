import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/presentation/widgets/boss_card.dart';

void main() {
  Future<void> pumpBoss(WidgetTester tester, int daysLeft) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 240,
            height: 130,
            child: BossCard(daysLeft: daysLeft),
          ),
        ),
      ),
    );
  }

  testWidgets('muestra el título y los días que quedan', (tester) async {
    await pumpBoss(tester, 3);

    expect(find.text('JEFE SEMANAL'), findsOneWidget);
    expect(find.text('Quedan 3 días'), findsOneWidget);
  });

  testWidgets('usa el singular cuando queda un solo día', (tester) async {
    await pumpBoss(tester, 1);

    expect(find.text('Queda 1 día'), findsOneWidget);
  });
}