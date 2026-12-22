import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/core/utils/serbian_plural.dart';
import 'package:recepti_plan/core/utils/week_utils.dart';

void main() {
  group('WeekUtils', () {
    test('nedelja počinje ponedeljkom', () {
      final monday = DateTime(2026, 12, 21);
      expect(WeekUtils.startOfWeek(DateTime(2026, 12, 23, 18, 30)), monday);
      expect(WeekUtils.startOfWeek(DateTime(2026, 12, 27)), monday);
      expect(WeekUtils.startOfWeek(monday), monday);
    });

    test('nedelja preko granice godine', () {
      final start = WeekUtils.startOfWeek(DateTime(2027, 1, 1));
      expect(start, DateTime(2026, 12, 28));
      expect(WeekUtils.addWeeks(start, 1), DateTime(2027, 1, 4));
      expect(WeekUtils.weekLabel(start), '28.12. – 3.1.2027.');
    });

    test('ključ za bazu i nazad', () {
      final date = DateTime(2026, 3, 2);
      expect(WeekUtils.toKey(date), '2026-03-02');
      expect(WeekUtils.fromKey('2026-03-02'), date);
    });
  });

  group('srpska množina', () {
    test('porcije', () {
      expect(servingsLabel(1), '1 porcija');
      expect(servingsLabel(2), '2 porcije');
      expect(servingsLabel(4), '4 porcije');
      expect(servingsLabel(5), '5 porcija');
      expect(servingsLabel(11), '11 porcija');
      expect(servingsLabel(12), '12 porcija');
      expect(servingsLabel(21), '21 porcija');
      expect(servingsLabel(22), '22 porcije');
    });

    test('recepti', () {
      expect(recipesLabel(1), '1 recept');
      expect(recipesLabel(3), '3 recepta');
      expect(recipesLabel(25), '25 recepata');
    });
  });
}
