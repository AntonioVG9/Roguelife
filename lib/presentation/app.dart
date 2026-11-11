import 'package:flutter/material.dart';
import 'package:roguelife/presentation/screens/task_list_screen.dart';

class RogueLifeApp extends StatelessWidget {
  const RogueLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RogueLife',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TaskListScreen(),
    );
  }
}