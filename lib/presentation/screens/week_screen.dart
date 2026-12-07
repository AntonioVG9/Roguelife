import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/presentation/flows/task_form_flows.dart';
import 'package:roguelife/presentation/screens/task_list_screen.dart';
import 'package:roguelife/presentation/widgets/week_view.dart';
import 'package:roguelife/presentation/widgets/weekly_stats_header.dart';

/// Pantalla principal: estadísticas de la semana y sus siete días.
class WeekScreen extends ConsumerWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const WeeklyStatsHeader(),
              WeekView(
                // Provisional: abre la lista completa hasta que exista la
                // vista de día.
                onDayTap: (_) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TaskListScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openNewTaskForm(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}