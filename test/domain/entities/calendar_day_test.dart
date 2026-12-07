import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';

void main() {
  group('CalendarDay.fromDate', () {
    test('ignora la hora: la misma fecha a distintas horas es el mismo día', () {
      final morning = CalendarDay.fromDate(DateTime(2026, 12, 7, 0, 0));
      final night = CalendarDay.fromDate(DateTime(2026, 12, 7, 23, 59));

      expect(morning, night);
    });

    test('días distintos no son iguales', () {
      final monday = CalendarDay.fromDate(DateTime(2026, 12, 7));
      final tuesday = CalendarDay.fromDate(DateTime(2026, 12, 8));

      expect(monday, isNot(tuesday));
    });

    test('dos días iguales cuentan como un solo elemento en un Set', () {
      final days = {
        CalendarDay.fromDate(DateTime(2026, 12, 7, 9)),
        CalendarDay.fromDate(DateTime(2026, 12, 7, 20)),
      };

      expect(days.length, 1);
    });
  });

  group('CalendarDay.toDateTime y toIso', () {
    test('toDateTime devuelve la medianoche local del día', () {
      final day = CalendarDay.fromDate(DateTime(2026, 12, 7, 18, 30));

      expect(day.toDateTime(), DateTime(2026, 12, 7));
    });

    test('toIso rellena con ceros el mes y el día', () {
      final day = CalendarDay.fromDate(DateTime(2026, 3, 5));

      expect(day.toIso(), '2026-03-05');
    });
  });

  group('CalendarDay.parse', () {
    test('lo que se escribe con toIso se lee de vuelta igual', () {
      final day = CalendarDay.fromDate(DateTime(2026, 12, 7));

      expect(CalendarDay.parse(day.toIso()), day);
    });

    test('una fecha que no existe o un texto roto es un error', () {
      expect(() => CalendarDay.parse('2026-02-30'), throwsFormatException);
      expect(() => CalendarDay.parse('hola'), throwsFormatException);
    });
  });
}