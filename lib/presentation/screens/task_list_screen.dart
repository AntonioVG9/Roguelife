import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';
import 'package:roguelife/presentation/labels/task_labels.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';
import 'package:roguelife/presentation/widgets/add_task_dialog.dart';
import 'package:roguelife/presentation/widgets/weekly_stats_header.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListProvider);
    final notifier = ref.read(taskListProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis tareas')),
      body: Column(
        children: [
          const WeeklyStatsHeader(),
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text('Error: $error')),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const Center(child: Text('Todavía no tienes tareas'));
                }
                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return ListTile(
                      leading: Checkbox(
                        value: task.isCompleted,
                        onChanged: (_) => notifier.toggleTask(task),
                      ),
                      title: Text(
                        task.title,
                        style: task.isCompleted
                            ? const TextStyle(
                          decoration: TextDecoration.lineThrough,
                        )
                            : null,
                      ),
                      subtitle: Text(
                        '${task.scheduledFor.label}\n'
                            '${task.category.label} · ${task.difficulty.label} · '
                            '${task.difficulty.xp} XP',
                      ),
                      isThreeLine: true,
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => notifier.deleteTask(task.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final data = await showDialog<NewTaskData>(
            context: context,
            builder: (_) => const AddTaskDialog(),
          );
          if (data != null) {
            notifier.addTask(
              title: data.title,
              scheduledFor: data.scheduledFor,
              difficulty: data.difficulty,
              category: data.category,
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}