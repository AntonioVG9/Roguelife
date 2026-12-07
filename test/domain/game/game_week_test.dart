import 'package:flutter_test/flutter_test.dart';
import 'package:roguelife/domain/entities/calendar_day.dart';
import 'package:roguelife/domain/game/game_week.dart';

void main() {
  group('GameWeek', () {
    test('empieza el lunes a medianoche, aunque sea del mes anterior', () {
      final week = GameWeek.containing(DateTime(2026, 12, 2, 15, 30));

      expect(week.start, DateTime(2026, 11, 30));
    });

    test('un domingo pertenece a la semana que empezó el lunes anterior', () {
      final week = GameWeek.containing(DateTime(2026, 12, 6, 23, 59, 59));

      expect(week.start, DateTime(2026, 11, 30));
    });

    test('el lunes a medianoche empieza una semana nueva', () {
      final week = GameWeek.containing(DateTime(2026, 12, 7));

      expect(week.start, DateTime(2026, 12, 7));
    });

    test('termina el lunes siguiente a medianoche', () {
      final week = GameWeek.containing(DateTime(2026, 12, 2));

      expect(week.end, DateTime(2026, 12, 7));
    });

    test('contains incluye el inicio y excluye el final', () {
      final week = GameWeek.containing(DateTime(2026, 12, 2));
      const oneSecond = Duration(seconds: 1);

      expect(week.contains(week.start), true);
      expect(week.contains(week.end.subtract(oneSecond)), true);
      expect(week.contains(week.end), false);
      expect(week.contains(week.start.subtract(oneSecond)), false);
    });

    test('next devuelve la semana siguiente', () {
      final week = GameWeek.containing(DateTime(2026, 12, 2));

      expect(week.next.start, week.end);
    });

    test('funciona al cruzar el cambio de año', () {
      final week = GameWeek.containing(DateTime(2027, 1, 1));

      expect(week.start, DateTime(2026, 12, 28));
      expect(week.end, DateTime(2027, 1, 4));
    });

    test('dos momentos de la misma semana dan la misma semana', () {
      final monday = GameWeek.containing(DateTime(2026, 12, 7, 8));
      final sunday = GameWeek.containing(DateTime(2026, 12, 13, 22));

      expect(monday, sunday);
    });

    test('days devuelve los siete días, de lunes a domingo', () {
      final week = GameWeek.containing(DateTime(2026, 12, 2));

      expect(week.days, hasLength(7));
      expect(week.days.first, CalendarDay.fromDate(DateTime(2026, 11, 30)));
      expect(week.days.last, CalendarDay.fromDate(DateTime(2026, 12, 6)));
    });

    test('days sigue siendo correcto al cruzar el cambio de año', () {
      final week = GameWeek.containing(DateTime(2027, 1, 1));

      expect(week.days[3], CalendarDay.fromDate(DateTime(2026, 12, 31)));
      expect(week.days[4], CalendarDay.fromDate(DateTime(2027, 1, 1)));
    });

    test('daysLeftFrom cuenta desde 7 el lunes hasta 1 el domingo', () {
      final week = GameWeek.containing(DateTime(2026, 12, 2));

      expect(week.daysLeftFrom(week.days[0]), 7);
      expect(week.daysLeftFrom(week.days[2]), 5);
      expect(week.daysLeftFrom(week.days[6]), 1);
    });

    test('daysLeftFrom falla con un día que no es de la semana', () {
      final week = GameWeek.containing(DateTime(2026, 12, 2));
      final nextMonday = CalendarDay.fromDate(DateTime(2026, 12, 7));

      expect(() => week.daysLeftFrom(nextMonday), throwsArgumentError);
    });
  });
}