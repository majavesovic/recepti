/// Pomoćne funkcije za rad sa nedeljama (nedelja počinje ponedeljkom).
class WeekUtils {
  WeekUtils._();

  static const dayNames = [
    'Ponedeljak',
    'Utorak',
    'Sreda',
    'Četvrtak',
    'Petak',
    'Subota',
    'Nedelja',
  ];

  static const shortDayNames = ['Pon', 'Uto', 'Sre', 'Čet', 'Pet', 'Sub', 'Ned'];

  /// Ponedeljak (u ponoć) nedelje kojoj pripada [date].
  static DateTime startOfWeek(DateTime date) =>
      DateTime(date.year, date.month, date.day - (date.weekday - DateTime.monday));

  static DateTime addWeeks(DateTime weekStart, int weeks) =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + 7 * weeks);

  static DateTime dayOfWeek(DateTime weekStart, int dayIndex) =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + dayIndex);

  /// Ključ za bazu, npr. "2026-12-21".
  static String toKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime fromKey(String key) {
    final parts = key.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  /// "21.12." ili "21.12.2026." kada je [withYear] tačno.
  static String formatDate(DateTime date, {bool withYear = false}) =>
      '${date.day}.${date.month}.${withYear ? '${date.year}.' : ''}';

  /// "21.12. – 27.12.2026."
  static String weekLabel(DateTime weekStart) {
    final end = dayOfWeek(weekStart, 6);
    return '${formatDate(weekStart)} – ${formatDate(end, withYear: true)}';
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
