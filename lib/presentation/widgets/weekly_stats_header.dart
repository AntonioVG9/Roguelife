import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/domain/entities/task_category.dart';
import 'package:roguelife/domain/game/level_scale.dart';
import 'package:roguelife/presentation/providers/weekly_stats_provider.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';
import 'package:roguelife/presentation/widgets/stat_bar.dart';

/// Avatar y estadísticas de la semana actual.
class WeeklyStatsHeader extends ConsumerWidget {
  const WeeklyStatsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(weeklyStatsProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          // Provisional: se sustituirá por la ilustración del avatar.
          const Icon(
            Icons.account_circle_outlined,
            size: 96,
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: statsAsync.when(
              loading: () => const SizedBox(height: 96),
              error: (error, stackTrace) => Text('Error: $error'),
              data: (stats) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final category in TaskCategory.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: StatBar(
                        category: category,
                        progress: LevelScale.progressFor(stats.xpOf(category)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}