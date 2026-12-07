import 'package:flutter/material.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';
import 'package:roguelife/presentation/labels/task_category_style.dart';
import 'package:roguelife/presentation/labels/task_labels.dart';

class NewTaskData {
  const NewTaskData({
    required this.title,
    required this.scheduledFor,
    required this.difficulty,
    required this.category,
  });

  final String title;
  final CalendarDay scheduledFor;
  final TaskDifficulty difficulty;
  final TaskCategory category;
}

class AddTaskDialog extends StatefulWidget {
  const AddTaskDialog({super.key});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _controller = TextEditingController();
  TaskDifficulty _difficulty = TaskDifficulty.medium;
  TaskCategory? _category;
  CalendarDay _day = CalendarDay.fromDate(DateTime.now());

  bool get _canSubmit =>
      _controller.text.trim().isNotEmpty && _category != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final today = CalendarDay.fromDate(DateTime.now()).toDateTime();
    final picked = await showDatePicker(
      context: context,
      initialDate: _day.toDateTime(),
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
    );
    if (picked != null && mounted) {
      setState(() => _day = CalendarDay.fromDate(picked));
    }
  }

  void _submit() {
    Navigator.of(context).pop(
      NewTaskData(
        title: _controller.text.trim(),
        scheduledFor: _day,
        difficulty: _difficulty,
        category: _category!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: const Text('Nueva tarea'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Título'),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_canSubmit) _submit();
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.event),
              title: const Text('Día'),
              subtitle: Text(_day.label),
              onTap: _pickDay,
            ),
            const SizedBox(height: 8),
            Text('Dificultad', style: textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<TaskDifficulty>(
              segments: [
                for (final difficulty in TaskDifficulty.values)
                  ButtonSegment(value: difficulty, label: Text(difficulty.label)),
              ],
              selected: {_difficulty},
              onSelectionChanged: (selection) {
                setState(() => _difficulty = selection.first);
              },
            ),
            const SizedBox(height: 4),
            Text('${_difficulty.xp} XP', style: textTheme.bodySmall),
            const SizedBox(height: 20),
            Text('Categoría', style: textTheme.labelLarge),
            for (final category in TaskCategory.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                selected: _category == category,
                leading: Icon(category.icon, color: category.color),
                title: Text(category.label),
                subtitle: Text(category.description),
                trailing: _category == category ? const Icon(Icons.check) : null,
                onTap: () => setState(() => _category = category),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: const Text('Añadir'),
        ),
      ],
    );
  }
}