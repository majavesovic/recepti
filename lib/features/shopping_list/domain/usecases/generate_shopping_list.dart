import '../../../../core/constants.dart';
import '../../../meal_plan/domain/repositories/meal_plan_repository.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/domain/repositories/recipe_repository.dart';
import '../entities/shopping_item.dart';
import '../repositories/shopping_list_repository.dart';
import '../services/ingredient_aggregator.dart';

/// Generiše spisak za kupovinu iz nedeljnog plana:
/// recepti iz plana → sastojci skalirani na broj porcija → spajanje istih
/// sastojaka → primena čekiranja → dodavanje ručnih stavki.
class GenerateShoppingList {
  GenerateShoppingList({
    required MealPlanRepository plan,
    required RecipeRepository recipes,
    required ShoppingListRepository shopping,
    IngredientAggregator aggregator = const IngredientAggregator(),
    int baseServings = AppConstants.baseServings,
  })  : _plan = plan,
        _recipes = recipes,
        _shopping = shopping,
        _aggregator = aggregator,
        _baseServings = baseServings;

  final MealPlanRepository _plan;
  final RecipeRepository _recipes;
  final ShoppingListRepository _shopping;
  final IngredientAggregator _aggregator;
  final int _baseServings;

  Future<List<ShoppingItem>> call(DateTime weekStart) async {
    final entries = await _plan.getWeek(weekStart);
    final recipeCache = <String, Recipe?>{};
    final sources = <IngredientSource>[];

    for (final entry in entries) {
      if (!recipeCache.containsKey(entry.recipeId)) {
        recipeCache[entry.recipeId] = await _recipes.getCachedRecipe(entry.recipeId);
      }
      final recipe = recipeCache[entry.recipeId];
      if (recipe == null) continue;
      final factor = entry.servings / _baseServings;
      for (final ingredient in recipe.ingredients) {
        sources.add(
          IngredientSource(
            ingredient: ingredient,
            recipeName: recipe.name,
            factor: factor,
          ),
        );
      }
    }

    final checked = await _shopping.getCheckedKeys(weekStart);
    final generated = _aggregator
        .aggregate(sources)
        .map((item) => item.copyWith(checked: checked.contains(item.key)))
        .toList();
    final manual = await _shopping.getManualItems(weekStart);
    return [...generated, ...manual];
  }
}
