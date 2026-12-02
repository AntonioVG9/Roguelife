class GameWeek {
  GameWeek._(this.start);

  factory GameWeek.containing(DateTime moment) {
    final local = moment.toLocal();
    final daysSinceMonday = local.weekday - DateTime.monday;
    return GameWeek._(
      DateTime(local.year, local.month, local.day - daysSinceMonday),
    );
  }

  /// Lunes a las 00:00, hora local.
  final DateTime start;

  /// Lunes siguiente a las 00:00. Ya pertenece a la semana siguiente.
  DateTime get end => DateTime(start.year, start.month, start.day + 7);

  GameWeek get next => GameWeek._(end);

  bool contains(DateTime moment) {
    return !moment.isBefore(start) && moment.isBefore(end);
  }

  @override
  bool operator ==(Object other) => other is GameWeek && other.start == start;

  @override
  int get hashCode => start.hashCode;

  @override
  String toString() => 'GameWeek($start)';
}