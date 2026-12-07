import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/presentation/flows/coming_soon.dart';
import 'package:roguelife/presentation/flows/task_form_flows.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';
import 'package:roguelife/presentation/providers/day_tasks_provider.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';
import 'package:roguelife/presentation/widgets/app_nav_bar.dart';
import 'package:roguelife/presentation/widgets/task_card.dart';

/// Las tareas de un día. Pulsar una tarea la edita; el rombo la completa.
class DayScreen extends ConsumerWidget {
  const DayScreen({super.key, required this.day});

  final CalendarDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(dayTasksProvider(day));
    final notifier = ref.read(taskListProvider.notifier);

    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Material(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  day.weekdayName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 4,
                  ),
                ),
              ),
              Expanded(
                child: tasksAsync.when(
                  loading: () =>
                  const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) =>
                      Center(child: Text('Error: $error')),
                  data: (tasks) {
                    if (tasks.isEmpty) {
                      return const Center(
                        child: Text('No hay tareas para este día'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: tasks.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return TaskCard(
                          task: task,
                          onToggle: () => notifier.toggleTask(task),
                          onTap: () => openEditTaskForm(context, ref, task),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppNavBar(
        onProfile: () => showComingSoon(context),
        onAdd: () => openNewTaskForm(context, ref, initialDay: day),
        onCalendar: () => showComingSoon(context),
      ),
    );
  }
}