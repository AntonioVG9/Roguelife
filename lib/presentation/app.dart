import 'package:flutter/material.dart';
import 'package:roguelife/presentation/screens/task_list_screen.dart';
import 'package:roguelife/presentation/theme/app_theme.dart';

class RogueLifeApp extends StatelessWidget {
  const RogueLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RogueLife',
        theme: buildAppTheme(),
        home: const TaskListScreen(),
      );

    }
}