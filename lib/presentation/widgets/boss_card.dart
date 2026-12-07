import 'package:flutter/material.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';

/// La tarjeta del jefe semanal, con los días que quedan para enfrentarlo.
class BossCard extends StatelessWidget {
  const BossCard({super.key, required this.daysLeft});

  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    const whiteText = TextStyle(color: Colors.white);

    return Material(
      color: AppColors.boss,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'JEFE SEMANAL',
              style: whiteText.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              daysLeft == 1 ? 'Queda 1 día' : 'Quedan $daysLeft días',
              style: whiteText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}