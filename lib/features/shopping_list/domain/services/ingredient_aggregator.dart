import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/domain/services/measure_parser.dart';
import '../entities/shopping_item.dart';

/// Sastojak iz jednog obroka u planu, sa faktorom skaliranja porcija.
class IngredientSource {
  const IngredientSource({
    required this.ingredient,
    required this.recipeName,
    this.factor = 1,
  });

  final Ingredient ingredient;
  final String recipeName;
  final double factor;
}

/// Spaja iste sastojke iz više recepata u jednu stavku spiska.
///
/// * Nazivi se normalizuju (mala slova, jednina): "Eggs" i "egg" su ista stavka.
/// * Količine se sabiraju po jedinici; kg se svodi na g, l na ml.
/// * Mere bez broja ("to taste") se čuvaju kao napomene, bez duplikata.
class IngredientAggregator {
  const IngredientAggregator();

  static String normalizeKey(String name) {
    var key = name.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
    if (key.length > 3) {
      if (key.endsWith('oes')) {
        key = key.substring(0, key.length - 2);
      } else if (key.endsWith('ies')) {
        key = '${key.substring(0, key.length - 3)}y';
      } else if (key.endsWith('s') && !key.endsWith('ss') && !key.endsWith('us')) {
        key = key.substring(0, key.length - 1);
      }
    }
    return key;
  }

  static (String, double) toBaseUnit(String unit, double quantity) => switch (unit) {
        'kg' => ('g', quantity * 1000),
        'l' => ('ml', quantity * 1000),
        'dl' => ('ml', quantity * 100),
        _ => (unit, quantity),
      };

  List<ShoppingItem> aggregate(Iterable<IngredientSource> sources) {
    final accumulators = <String, _Accumulator>{};

    for (final source in sources) {
      final key = normalizeKey(source.ingredient.name);
      if (key.isEmpty) continue;
      final acc = accumulators.putIfAbsent(
        key,
        () => _Accumulator(key, _displayName(source.ingredient.name)),
      );
      acc.recipes.add(source.recipeName);

      final parsed = MeasureParser.parse(source.ingredient.measure);
      final quantity = parsed.quantity;
      if (quantity != null) {
        final (unit, value) = toBaseUnit(parsed.unit, quantity * source.factor);
        acc.amounts[unit] = (acc.amounts[unit] ?? 0) + value;
      } else if (parsed.note.isNotEmpty) {
        acc.notes.add(parsed.note);
      }
    }

    final items = accumulators.values
        .map(
          (acc) => ShoppingItem(
            key: acc.key,
            name: acc.name,
            amounts: Map.unmodifiable(acc.amounts),
            notes: List.unmodifiable(acc.notes),
            recipeNames: List.unmodifiable(acc.recipes),
          ),
        )
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return items;
  }

  static String _displayName(String name) {
    final trimmed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return trimmed;
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}

class _Accumulator {
  _Accumulator(this.key, this.name);

  final String key;
  final String name;
  final Map<String, double> amounts = {};
  final Set<String> notes = {};
  final Set<String> recipes = {};
}
