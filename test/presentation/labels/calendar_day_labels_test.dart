import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/presentation/labels/calendar_day_labels.dart';

void main() {
  test('el texto incluye el día de la semana y la fecha', () {
    final monday = CalendarDay.fromDate(DateTime(2026, 12, 7));

    expect(monday.label, 'Lunes 7/12/2026');
  });

  test('el domingo es el último día de la semana', () {
    final sunday = CalendarDay.fromDate(DateTime(2026, 12, 13));

    expect(sunday.label, 'Domingo 13/12/2026');
  });

  test('weekdayName da solo el nombre del día', () {
    final wednesday = CalendarDay.fromDate(DateTime(2026, 12, 9));

    expect(wednesday.weekdayName, 'Miércoles');
  });
}