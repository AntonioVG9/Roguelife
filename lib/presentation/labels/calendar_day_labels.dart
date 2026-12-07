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
  /// Por ejemplo: "Lunes 7/12/2026".
  String get label {
    final weekday = _weekdayNames[toDateTime().weekday - 1];
    return '$weekday $day/$month/$year';
  }
}