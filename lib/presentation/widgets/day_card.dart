import 'package:flutter/material.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';
import 'package:roguelife/presentation/labels/task_category_style.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';

/// La tarjeta de un día: su nombre, un punto por tarea y las completadas.
class DayCard extends StatelessWidget {
  const DayCard({
    super.key,
    required this.day,
    required this.tasks,
    required this.isToday,
    this.onTap,
  });

  final CalendarDay day;
  final List<Task> tasks;
  final bool isToday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final done = tasks.where((task) => task.isCompleted).length;

    return Semantics(
      button: onTap != null,
      label: '${day.weekdayName}: $done de ${tasks.length} tareas completadas',
      excludeSemantics: true,
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: isToday
              ? const BorderSide(color: AppColors.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    day.weekdayName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ClipRect(
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final task in tasks) _TaskDot(task: task),
                      ],
                    ),
                  ),
                ),
                if (tasks.isNotEmpty)
                  Text(
                    '$done/${tasks.length}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskDot extends StatelessWidget {
  const _TaskDot({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final color = task.category.color;

    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: task.isCompleted ? color : Colors.transparent,
        border: Border.all(color: color, width: 2),
      ),
    );
  }
}