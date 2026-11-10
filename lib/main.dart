import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roguelife/presentation/app.dart';

void main() {
  runApp(const ProviderScope(child: RogueLifeApp()));
}