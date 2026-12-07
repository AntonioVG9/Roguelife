import 'package:flutter/material.dart';

/// Aviso para los botones cuya pantalla todavía no existe.
void showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('Próximamente')));
}