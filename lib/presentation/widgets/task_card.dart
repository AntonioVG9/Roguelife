import 'package:flutter/material.dart';
import 'package:roguelife/domain/entities/task.dart';
import 'package:roguelife/presentation/labels/task_category_style.dart';
import 'package:roguelife/presentation/labels/task_labels.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';

/// Una tarea dentro de la vista de día.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    this.onTap,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: onToggle,
                    tooltip: task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como hecha',
                    icon: Icon(
                      task.isCompleted ? Icons.diamond : Icons.diamond_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (task.description.isNotEmpty)
                            Text(task.description, style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: task.category.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(task.category.label, style: textTheme.bodySmall),
                    const Spacer(),
                    Text('+${task.difficulty.xp}', style: textTheme.bodySmall),
                    const SizedBox(width: 2),
                    const Icon(Icons.star, size: 16, color: AppColors.xp),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}