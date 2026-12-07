import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:roguelife/presentation/theme/app_colors.dart';

/// Barra de navegación inferior: perfil, añadir tarea y calendario.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.onProfile,
    required this.onAdd,
    required this.onCalendar,
  });

  final VoidCallback onProfile;
  final VoidCallback onAdd;
  final VoidCallback onCalendar;

  static const _barHeight = 64.0;
  static const _addSize = 76.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      // La mitad del rombo sobresale por encima de la barra.
      height: _addSize / 2 + _barHeight + bottomInset,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _barHeight + bottomInset,
            child: ColoredBox(
              color: AppColors.primary,
              child: Padding(
                padding: EdgeInsets.fromLTRB(32, 0, 32, bottomInset),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _NavIconButton(
                      tooltip: 'Perfil',
                      icon: Icons.account_circle_outlined,
                      onPressed: onProfile,
                    ),
                    _NavIconButton(
                      tooltip: 'Calendario',
                      icon: Icons.calendar_month_outlined,
                      onPressed: onCalendar,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: _AddButton(onPressed: onAdd),
          ),
        ],
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 36,
      icon: Icon(icon, color: Colors.white),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Añadir tarea',
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      iconSize: AppNavBar._addSize,
      constraints: const BoxConstraints.tightFor(
        width: AppNavBar._addSize,
        height: AppNavBar._addSize,
      ),
      icon: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const Icon(Icons.add, color: Colors.white, size: 36),
        ],
      ),
    );
  }
}