import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/presentation/widgets/app_nav_bar.dart';

void main() {
  Future<void> pumpBar(
      WidgetTester tester, {
        VoidCallback? onProfile,
        VoidCallback? onAdd,
        VoidCallback? onCalendar,
      }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppNavBar(
            onProfile: onProfile ?? () {},
            onAdd: onAdd ?? () {},
            onCalendar: onCalendar ?? () {},
          ),
        ),
      ),
    );
  }

  testWidgets('muestra los tres botones', (tester) async {
    await pumpBar(tester);

    expect(find.byTooltip('Perfil'), findsOneWidget);
    expect(find.byTooltip('Añadir tarea'), findsOneWidget);
    expect(find.byTooltip('Calendario'), findsOneWidget);
  });

  testWidgets('cada botón avisa solo de su propia pulsación', (tester) async {
    var profile = 0;
    var add = 0;
    var calendar = 0;
    await pumpBar(
      tester,
      onProfile: () => profile++,
      onAdd: () => add++,
      onCalendar: () => calendar++,
    );

    await tester.tap(find.byTooltip('Perfil'));
    await tester.tap(find.byTooltip('Añadir tarea'));
    await tester.tap(find.byTooltip('Añadir tarea'));
    await tester.tap(find.byTooltip('Calendario'));

    expect(profile, 1);
    expect(add, 2);
    expect(calendar, 1);
  });
}