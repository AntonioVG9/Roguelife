enum TaskDifficulty {
  easy(xp: 10),
  medium(xp: 25),
  hard(xp: 50);

  const TaskDifficulty({required this.xp});

  final int xp;
}