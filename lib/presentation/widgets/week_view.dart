import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/presentation/providers/week_providers.dart';
import 'package:roguelife/presentation/widgets/boss_card.dart';
import 'package:roguelife/presentation/widgets/day_card.dart';

/// Los siete días de la semana actual y la tarjeta del jefe semanal.
class WeekView extends ConsumerWidget {
  const WeekView({super.key, required this.onDayTap});

  final void Function(CalendarDay day) onDayTap;

  static const _gap = 8.0;
  static const _cardHeight = 130.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(currentWeekProvider);
    final today = ref.watch(todayProvider);
    final tasksAsync = ref.watch(weekTasksProvider);

    return Padding(
      // El espacio de abajo evita que el botón "+" tape la última fila.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      child: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        data: (byDay) => LayoutBuilder(
          builder: (context, constraints) {
            // Tres columnas. Se redondea hacia abajo para que un error de
            // decimales no empuje una tarjeta a la fila siguiente.
            final cardWidth =
            ((constraints.maxWidth - 2 * _gap) / 3).floorToDouble();

            return Wrap(
              spacing: _gap,
              runSpacing: _gap,
              children: [
                for (final day in week.days)
                  SizedBox(
                    width: cardWidth,
                    height: _cardHeight,
                    child: DayCard(
                      day: day,
                      tasks: byDay[day]!,
                      isToday: day == today,
                      onTap: () => onDayTap(day),
                    ),
                  ),
                SizedBox(
                  width: cardWidth * 2 + _gap,
                  height: _cardHeight,
                  child: BossCard(daysLeft: week.daysLeftFrom(today)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}