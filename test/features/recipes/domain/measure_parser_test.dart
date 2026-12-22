import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/features/recipes/domain/services/measure_parser.dart';

void main() {
  group('MeasureParser.parse', () {
    test('broj zalepljen uz jedinicu', () {
      final m = MeasureParser.parse('200g');
      expect(m.quantity, 200);
      expect(m.unit, 'g');
      expect(m.note, '');
    });

    test('mešoviti razlomak i množina jedinice', () {
      final m = MeasureParser.parse('1 1/2 cups');
      expect(m.quantity, closeTo(1.5, 1e-9));
      expect(m.unit, 'cup');
    });

    test('običan razlomak', () {
      final m = MeasureParser.parse('1/2 tsp');
      expect(m.quantity, closeTo(0.5, 1e-9));
      expect(m.unit, 'tsp');
    });

    test('unicode razlomak samostalno i posle broja', () {
      expect(MeasureParser.parse('½ cup').quantity, closeTo(0.5, 1e-9));
      final m = MeasureParser.parse('1½ tbs');
      expect(m.quantity, closeTo(1.5, 1e-9));
      expect(m.unit, 'tbsp');
    });

    test('količina bez jedinice zadržava opis kao napomenu', () {
      final m = MeasureParser.parse('2 Large');
      expect(m.quantity, 2);
      expect(m.unit, '');
      expect(m.note, 'large');
    });

    test('mera bez broja nema količinu', () {
      final m = MeasureParser.parse('To taste');
      expect(m.hasQuantity, isFalse);
      expect(m.note, 'to taste');
    });

    test('opseg uzima gornju granicu', () {
      final m = MeasureParser.parse('2-3 cloves');
      expect(m.quantity, 3);
      expect(m.unit, 'clove');
    });

    test('decimalni zarez', () {
      final m = MeasureParser.parse('1,5 kg');
      expect(m.quantity, closeTo(1.5, 1e-9));
      expect(m.unit, 'kg');
    });

    test('prazna mera', () {
      final m = MeasureParser.parse('   ');
      expect(m.hasQuantity, isFalse);
      expect(m.note, '');
    });
  });

  group('MeasureParser.formatQuantity', () {
    test('celi brojevi bez decimala', () {
      expect(MeasureParser.formatQuantity(2), '2');
      expect(MeasureParser.formatQuantity(150), '150');
    });

    test('česti razlomci', () {
      expect(MeasureParser.formatQuantity(0.5), '1/2');
      expect(MeasureParser.formatQuantity(1.75), '1 3/4');
      expect(MeasureParser.formatQuantity(1 / 3), '1/3');
    });

    test('ostale vrednosti', () {
      expect(MeasureParser.formatQuantity(2.4), '2.4');
      expect(MeasureParser.formatQuantity(123.6), '124');
    });
  });

  group('MeasureParser.scale', () {
    test('udvostručavanje', () {
      expect(MeasureParser.scale('200g', 2), '400 g');
    });

    test('razlomak puta tri', () {
      expect(MeasureParser.scale('1/2 tsp', 3), '1 1/2 tsp');
    });

    test('polovina sa opisom', () {
      expect(MeasureParser.scale('2 Large', 0.5), '1 large');
    });

    test('mera bez količine i faktor 1 ostaju neizmenjeni', () {
      expect(MeasureParser.scale('to taste', 2), 'to taste');
      expect(MeasureParser.scale('200g', 1), '200g');
    });
  });
}
