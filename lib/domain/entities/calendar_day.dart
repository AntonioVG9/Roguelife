/// Un día del calendario (año, mes, día), sin hora.
class CalendarDay {
  const CalendarDay._(this.year, this.month, this.day);

  /// El día que corresponde a [date] en hora local. Ignora la hora.
  factory CalendarDay.fromDate(DateTime date) {
    final local = date.toLocal();
    return CalendarDay._(local.year, local.month, local.day);
  }

  /// Lee un texto con formato `2026-12-07`.
  factory CalendarDay.parse(String text) {
    final parts = text.split('-');
    if (parts.length != 3) {
      throw FormatException('Fecha no válida: $text');
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      throw FormatException('Fecha no válida: $text');
    }
    // DateTime corrige las fechas imposibles (30 de febrero pasa a marzo).
    // Si lo que sale no coincide con lo que entró, la fecha no existía.
    final check = DateTime(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      throw FormatException('Fecha no válida: $text');
    }
    return CalendarDay._(year, month, day);
  }

  final int year;
  final int month;
  final int day;

  /// La medianoche local de este día.
  DateTime toDateTime() => DateTime(year, month, day);

  /// Formato `2026-12-07`, el que se guardará en la base de datos.
  String toIso() => '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is CalendarDay &&
          other.year == year &&
          other.month == month &&
          other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'CalendarDay(${toIso()})';
}