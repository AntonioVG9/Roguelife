import 'package:flutter/material.dart';

class RogueLifeApp extends StatelessWidget {
  const RogueLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RogueLife',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('RogueLife')),
      ),
    );
  }
}