import 'package:flutter/material.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/game/level_scale.dart';
import 'package:roguelife/presentation/labels/task_category_style.dart';
import 'package:roguelife/presentation/labels/task_labels.dart';

/// Una estadística: icono de la categoría y barra con su nivel y su XP.
class StatBar extends StatelessWidget {
  const StatBar({super.key, required this.category, required this.progress});

  final TaskCategory category;
  final LevelProgress progress;

  @override
  Widget build(BuildContext context) {
    final color = category.color;

    return Row(
      children: [
        Icon(category.icon, color: color, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.fraction,
                  minHeight: 18,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.25),
                  semanticsLabel: '${category.label}: nivel ${progress.level}',
                ),
              ),
              Text(
                'Nv ${progress.level} · '
                    '${progress.xpIntoLevel}/${progress.xpForNextLevel}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}