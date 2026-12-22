import '../../../../core/constants.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/domain/repositories/recipe_repository.dart';
import '../entities/plan_entry.dart';
import '../repositories/meal_plan_repository.dart';

/// Dodaje recept u plan. Recept se prvo čuva lokalno, tako da plan
/// i spisak za kupovinu rade i bez mreže.
class AddRecipeToPlan {
  AddRecipeToPlan(this._recipes, this._plan);

  final RecipeRepository _recipes;
  final MealPlanRepository _plan;

  Future<void> call({
    required Recipe recipe,
    required DateTime weekStart,
    required int dayIndex,
    required MealType mealType,
    required int servings,
  }) async {
    if (dayIndex < 0 || dayIndex > 6) {
      throw ArgumentError.value(dayIndex, 'dayIndex', 'mora biti 0–6');
    }
    if (servings < AppConstants.minServings || servings > AppConstants.maxServings) {
      throw ArgumentError.value(servings, 'servings', 'van dozvoljenog opsega');
    }
    await _recipes.cacheRecipe(recipe);
    await _plan.addEntry(
      PlanEntry(
        weekStart: weekStart,
        dayIndex: dayIndex,
        mealType: mealType,
        recipeId: recipe.id,
        servings: servings,
      ),
    );
  }
}
