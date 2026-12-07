import 'package:flutter/material.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/entities/task_difficulty.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';
import 'package:roguelife/presentation/labels/task_category_style.dart';
import 'package:roguelife/presentation/labels/task_labels.dart';

/// Los datos que el usuario rellena en el formulario.
class TaskFormData {
  const TaskFormData({
    required this.title,
    required this.description,
    required this.scheduledFor,
    required this.difficulty,
    required this.category,
  });

  final String title;
  final String description;
  final CalendarDay scheduledFor;
  final TaskDifficulty difficulty;
  final TaskCategory category;
}

/// Lo que devuelve el formulario al cerrarse (o nada, si se cancela).
sealed class TaskFormResult {
  const TaskFormResult();
}

final class TaskFormSaved extends TaskFormResult {
  const TaskFormSaved(this.data);

  final TaskFormData data;
}

final class TaskFormDeleted extends TaskFormResult {
  const TaskFormDeleted();
}

/// Formulario para crear una tarea o, si se le da [task], para editarla.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.today,
    this.task,
    this.initialDay,
  });

  final CalendarDay today;
  final Task? task;

  /// Día con el que arranca una tarea nueva. Si es nulo, se usa [today].
  final CalendarDay? initialDay;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late TaskDifficulty _difficulty;
  TaskCategory? _category;
  late CalendarDay _day;

  bool get _isEditing => widget.task != null;

  /// En una tarea completada, dificultad y categoría no se pueden cambiar.
  bool get _xpLocked => widget.task?.isCompleted ?? false;

  bool get _canSubmit => _title.text.trim().isNotEmpty && _category != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _title = TextEditingController(text: task?.title);
    _description = TextEditingController(text: task?.description);
    _difficulty = task?.difficulty ?? TaskDifficulty.medium;
    _category = task?.category;
    _day = task?.scheduledFor ?? widget.initialDay ?? widget.today;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final today = widget.today.toDateTime();
    final current = _day.toDateTime();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      // Una tarea ya planificada en el pasado debe poder mostrarse.
      firstDate: current.isBefore(today) ? current : today,
      lastDate: DateTime(
        widget.today.year + 2,
        widget.today.month,
        widget.today.day,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _day = CalendarDay.fromDate(picked));
    }
  }

  void _save() {
    Navigator.of(context).pop(
      TaskFormSaved(
        TaskFormData(
          title: _title.text.trim(),
          description: _description.text.trim(),
          scheduledFor: _day,
          difficulty: _difficulty,
          category: _category!,
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Eliminar tarea?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(const TaskFormDeleted());
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar tarea' : 'Nueva tarea'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Eliminar tarea',
              // Provisional: se sustituirá por la calavera.
              icon: const Icon(Icons.delete_outline),
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const Key('task-title'),
            controller: _title,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nombre'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('task-description'),
            controller: _description,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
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
            onSelectionChanged: _xpLocked
                ? null
                : (selection) => setState(() => _difficulty = selection.first),
          ),
          const SizedBox(height: 4),
          Text('${_difficulty.xp} XP', style: textTheme.bodySmall),
          const SizedBox(height: 20),
          Text('Categoría', style: textTheme.labelLarge),
          for (final category in TaskCategory.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              enabled: !_xpLocked,
              selected: _category == category,
              leading: Icon(category.icon, color: category.color),
              title: Text(category.label),
              subtitle: Text(category.description),
              trailing: _category == category ? const Icon(Icons.check) : null,
              onTap: () => setState(() => _category = category),
            ),
          if (_xpLocked)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'La dificultad y la categoría no se pueden cambiar en una '
                    'tarea completada. Márcala como pendiente para modificarlas.',
                style: textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _canSubmit ? _save : null,
            child: Text(_isEditing ? 'Guardar' : 'Añadir'),
          ),
        ],
      ),
    );
  }
}