import 'package:roguelife/domain/entities/calendar_day.dart';

const _weekdayNames = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

extension CalendarDayLabel on CalendarDay {
  /// Por ejemplo: "Lunes".
  String get weekdayName => _weekdayNames[toDateTime().weekday - 1];

  /// Por ejemplo: "Lunes 7/12/2026".
  String get label => '$weekdayName $day/$month/$year';
}
