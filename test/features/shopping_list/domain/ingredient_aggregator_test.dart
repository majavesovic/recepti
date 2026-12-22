import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/features/recipes/domain/entities/recipe.dart';
import 'package:recepti_plan/features/shopping_list/domain/entities/shopping_item.dart';
import 'package:recepti_plan/features/shopping_list/domain/services/ingredient_aggregator.dart';
import 'package:recepti_plan/features/shopping_list/domain/services/shopping_list_formatter.dart';

IngredientSource src(String name, String measure, String recipe, [double factor = 1]) =>
    IngredientSource(
      ingredient: Ingredient(name: name, measure: measure),
      recipeName: recipe,
      factor: factor,
    );

void main() {
  const aggregator = IngredientAggregator();

  group('IngredientAggregator.normalizeKey', () {
    test('mala slova, razmaci i jednina', () {
      expect(IngredientAggregator.normalizeKey('  Olive   Oil '), 'olive oil');
      expect(IngredientAggregator.normalizeKey('Eggs'), 'egg');
      expect(IngredientAggregator.normalizeKey('Tomatoes'), 'tomato');
      expect(IngredientAggregator.normalizeKey('Cherries'), 'cherry');
    });

    test('ne dira reči koje se završavaju na -ss i -us', () {
      expect(IngredientAggregator.normalizeKey('Asparagus'), 'asparagus');
      expect(IngredientAggregator.normalizeKey('Glass'), 'glass');
    });
  });

  group('IngredientAggregator.aggregate', () {
    final items = aggregator.aggregate([
      src('Sugar', '100g', 'Palačinke'),
      src('Eggs', '2', 'Palačinke'),
      src('Salt', 'to taste', 'Palačinke'),
      src('sugar', '0.2 kg', 'Kolač'),
      src('Egg', '1 large', 'Kolač', 2),
      src('Salt', 'To taste', 'Kolač'),
      src('Milk', '1 cup', 'Kolač'),
    ]);

    ShoppingItem byKey(String key) => items.firstWhere((i) => i.key == key);

    test('spaja iste sastojke i sortira po nazivu', () {
      expect(items.map((i) => i.name).toList(), ['Eggs', 'Milk', 'Salt', 'Sugar']);
    });

    test('sabira količine i svodi kg na g', () {
      expect(byKey('sugar').amounts, {'g': 300});
      expect(byKey('sugar').amountLabel, '300 g');
      expect(byKey('sugar').recipeNames, ['Palačinke', 'Kolač']);
    });

    test('primenjuje faktor porcija na komade', () {
      expect(byKey('egg').amounts, {'': 4});
      expect(byKey('egg').amountLabel, '4 kom.');
    });

    test('mere bez količine se ne dupliraju', () {
      expect(byKey('salt').notes, ['to taste']);
      expect(byKey('salt').amountLabel, 'to taste');
    });

    test('različite jedinice ostaju odvojene', () {
      final result = aggregator.aggregate([
        src('Butter', '2 tbsp', 'A'),
        src('Butter', '50g', 'B'),
      ]);
      expect(result.single.amountLabel, '2 tbsp + 50 g');
    });

    test('veliki zbir grama prikazuje se u kilogramima', () {
      final result = aggregator.aggregate([
        src('Flour', '700g', 'A'),
        src('Flour', '500g', 'B'),
      ]);
      expect(result.single.amountLabel, '1.2 kg');
    });
  });

  group('ShoppingListFormatter', () {
    test('deli samo nekupljene stavke', () {
      const items = [
        ShoppingItem(key: 'milk', name: 'Milk', amounts: {'cup': 1}),
        ShoppingItem(key: 'salt', name: 'Salt', checked: true),
        ShoppingItem(key: 'manual_1', name: 'Hleb', manualId: 1),
      ];
      expect(
        ShoppingListFormatter.toShareText('Spisak', items),
        'Spisak\n\n☐ Milk – 1 cup\n☐ Hleb',
      );
    });

    test('poruka kada je sve kupljeno', () {
      const items = [ShoppingItem(key: 'salt', name: 'Salt', checked: true)];
      expect(ShoppingListFormatter.toShareText('Spisak', items), 'Spisak\nSve je kupljeno!');
    });
  });
}
