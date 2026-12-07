import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/presentation/flows/coming_soon.dart';
import 'package:roguelife/presentation/flows/task_form_flows.dart';
import 'package:roguelife/presentation/screens/day_screen.dart';
import 'package:roguelife/presentation/widgets/app_nav_bar.dart';
import 'package:roguelife/presentation/widgets/week_view.dart';
import 'package:roguelife/presentation/widgets/weekly_stats_header.dart';

/// Pantalla principal: estadísticas de la semana y sus siete días.
class WeekScreen extends ConsumerWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const WeeklyStatsHeader(),
              WeekView(
                onDayTap: (day) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DayScreen(day: day),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppNavBar(
        onProfile: () => showComingSoon(context),
        onAdd: () => openNewTaskForm(context, ref),
        onCalendar: () => showComingSoon(context),
      ),
    );
  }
}