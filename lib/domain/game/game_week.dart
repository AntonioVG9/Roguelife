import 'package:roguelife/domain/entities/calendar_day.dart';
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

  /// Los siete días de la semana, de lunes a domingo.
  List<CalendarDay> get days => List.unmodifiable([
    for (var i = 0; i < 7; i++)
      CalendarDay.fromDate(DateTime(start.year, start.month, start.day + i)),
  ]);

  /// Días que quedan hasta el final de la semana desde [day], contándolo a él.
  /// Va de 7 (el lunes) a 1 (el domingo).
  int daysLeftFrom(CalendarDay day) {
    final index = days.indexOf(day);
    if (index == -1) {
      throw ArgumentError('$day no pertenece a $this.');
    }
    return 7 - index;
  }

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