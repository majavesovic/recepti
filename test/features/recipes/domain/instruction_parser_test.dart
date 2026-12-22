import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/features/recipes/domain/services/instruction_parser.dart';

void main() {
  group('InstructionParser.split', () {
    test('uklanja oznake STEP i Windows prelome redova', () {
      const text = 'STEP 1\r\nPreheat the oven.\r\n\r\nSTEP 2\r\nMix everything.';
      expect(InstructionParser.split(text), ['Preheat the oven.', 'Mix everything.']);
    });

    test('uklanja numeraciju na početku reda', () {
      const text = '1. Boil water.\n2) Add pasta.';
      expect(InstructionParser.split(text), ['Boil water.', 'Add pasta.']);
    });

    test('jedan pasus deli po rečenicama', () {
      const text = 'Boil water. Add pasta! Serve hot.';
      expect(InstructionParser.split(text), ['Boil water.', 'Add pasta!', 'Serve hot.']);
    });

    test('prazan tekst daje praznu listu', () {
      expect(InstructionParser.split(''), isEmpty);
    });
  });
}
