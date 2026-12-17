import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/presentation/providers/task_list_notifier.dart';
import 'package:roguelife/presentation/providers/week_providers.dart';
import 'package:roguelife/presentation/screens/task_form_screen.dart';

/// Abre el formulario para crear una tarea y, si se guarda, la añade.
Future<void> openNewTaskForm(
    BuildContext context,
    WidgetRef ref, {
      CalendarDay? initialDay,
    }) async {
  final notifier = ref.read(taskListProvider.notifier);

  final result = await _showForm(context, ref, initialDay: initialDay);

  if (result is TaskFormSaved) {
    final data = result.data;
    await notifier.addTask(
      title: data.title,
      description: data.description,
      scheduledFor: data.scheduledFor,
      difficulty: data.difficulty,
      category: data.category,
    );
  }
}

/// Abre el formulario para editar [task] y aplica lo que el usuario decida.
Future<void> openEditTaskForm(
    BuildContext context,
    WidgetRef ref,
    Task task,
    ) async {
  final notifier = ref.read(taskListProvider.notifier);

  final result = await _showForm(context, ref, task: task);

  switch (result) {
    case TaskFormSaved(:final data):
      await notifier.updateTask(
        task.copyWith(
          title: data.title,
          description: data.description,
          scheduledFor: data.scheduledFor,
          difficulty: data.difficulty,
          category: data.category,
        ),
      );
    case TaskFormDeleted():
      await notifier.deleteTask(task.id);
    case null:
      break;
  }
}

Future<TaskFormResult?> _showForm(
    BuildContext context,
    WidgetRef ref, {
      Task? task,
      CalendarDay? initialDay,
    }) {
  final today = ref.read(todayProvider);
  return Navigator.of(context).push<TaskFormResult>(
    MaterialPageRoute(
      builder: (_) => TaskFormScreen(
        today: today,
        task: task,
        initialDay: initialDay,
      ),
    ),
  );
}
