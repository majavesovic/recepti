import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/features/meal_plan/domain/entities/plan_entry.dart';
import 'package:recepti_plan/features/meal_plan/domain/repositories/meal_plan_repository.dart';
import 'package:recepti_plan/features/meal_plan/domain/usecases/add_recipe_to_plan.dart';
import 'package:recepti_plan/features/recipes/domain/entities/recipe.dart';
import 'package:recepti_plan/features/recipes/domain/entities/recipe_category.dart';
import 'package:recepti_plan/features/recipes/domain/entities/search_query.dart';
import 'package:recepti_plan/features/recipes/domain/repositories/recipe_repository.dart';
import 'package:recepti_plan/features/shopping_list/domain/entities/shopping_item.dart';
import 'package:recepti_plan/features/shopping_list/domain/repositories/shopping_list_repository.dart';
import 'package:recepti_plan/features/shopping_list/domain/usecases/generate_shopping_list.dart';

// ---- Lažne implementacije repozitorijuma (bez baze i mreže) ----

class FakeMealPlanRepository implements MealPlanRepository {
  final List<PlanEntry> entries = [];

  @override
  Future<List<PlanEntry>> getWeek(DateTime weekStart) async =>
      entries.where((e) => e.weekStart == weekStart).toList();

  @override
  Future<void> addEntry(PlanEntry entry) async => entries.add(entry);

  @override
  Future<void> updateServings(int entryId, int servings) async {}

  @override
  Future<void> removeEntry(int entryId) async {}

  @override
  Future<void> clearWeek(DateTime weekStart) async =>
      entries.removeWhere((e) => e.weekStart == weekStart);
}

class FakeRecipeRepository implements RecipeRepository {
  final Map<String, Recipe> cache = {};

  @override
  Future<void> cacheRecipe(Recipe recipe) async => cache[recipe.id] = recipe;

  @override
  Future<Recipe?> getCachedRecipe(String id) async => cache[id];

  @override
  Future<Recipe> getRecipe(String id) async => cache[id]!;

  @override
  Future<List<RecipeSummary>> search(SearchQuery query) => throw UnimplementedError();

  @override
  Future<List<RecipeCategory>> getCategories() => throw UnimplementedError();

  @override
  Future<Recipe> getRandomRecipe() => throw UnimplementedError();

  @override
  Future<List<RecipeSummary>> getFavorites() => throw UnimplementedError();

  @override
  Future<void> setFavorite(Recipe recipe, bool favorite) => throw UnimplementedError();
}

class FakeShoppingRepository implements ShoppingListRepository {
  final Set<String> checked = {};
  final List<ShoppingItem> manual = [];

  @override
  Future<Set<String>> getCheckedKeys(DateTime weekStart) async => checked;

  @override
  Future<void> setChecked(DateTime weekStart, String key, bool value) async =>
      value ? checked.add(key) : checked.remove(key);

  @override
  Future<List<ShoppingItem>> getManualItems(DateTime weekStart) async => manual;

  @override
  Future<void> addManualItem(DateTime weekStart, String name) async =>
      manual.add(ShoppingItem(key: 'manual_${manual.length}', name: name, manualId: manual.length));

  @override
  Future<void> setManualChecked(int id, bool checked) async {}

  @override
  Future<void> removeManualItem(int id) async {}

  @override
  Future<void> resetChecks(DateTime weekStart) async => checked.clear();
}

void main() {
  final week = DateTime(2026, 12, 21);
  const pancakes = Recipe(
    id: '1',
    name: 'Pancakes',
    ingredients: [
      Ingredient(name: 'Flour', measure: '200g'),
      Ingredient(name: 'Eggs', measure: '2'),
    ],
  );

  late FakeMealPlanRepository plan;
  late FakeRecipeRepository recipes;
  late FakeShoppingRepository shopping;
  late AddRecipeToPlan addToPlan;
  late GenerateShoppingList generate;

  setUp(() {
    plan = FakeMealPlanRepository();
    recipes = FakeRecipeRepository();
    shopping = FakeShoppingRepository();
    addToPlan = AddRecipeToPlan(recipes, plan);
    generate = GenerateShoppingList(
      plan: plan,
      recipes: recipes,
      shopping: shopping,
      baseServings: 4,
    );
  });

  test('AddRecipeToPlan čuva recept lokalno i dodaje obrok', () async {
    await addToPlan(
      recipe: pancakes,
      weekStart: week,
      dayIndex: 0,
      mealType: MealType.breakfast,
      servings: 4,
    );
    expect(recipes.cache.containsKey('1'), isTrue);
    expect(plan.entries.single.mealType, MealType.breakfast);
  });

  test('AddRecipeToPlan odbija nevažeći dan', () async {
    await expectLater(
      () => addToPlan(
        recipe: pancakes,
        weekStart: week,
        dayIndex: 7,
        mealType: MealType.lunch,
        servings: 2,
      ),
      throwsArgumentError,
    );
  });

  test('spisak sabira isti recept iz više obroka uz skaliranje porcija', () async {
    await addToPlan(recipe: pancakes, weekStart: week, dayIndex: 0, mealType: MealType.breakfast, servings: 4);
    await addToPlan(recipe: pancakes, weekStart: week, dayIndex: 2, mealType: MealType.breakfast, servings: 2);

    final items = await generate(week);

    final flour = items.firstWhere((i) => i.key == 'flour');
    final eggs = items.firstWhere((i) => i.key == 'egg');
    expect(flour.amountLabel, '300 g'); // 200 g × 1 + 200 g × 0.5
    expect(eggs.amountLabel, '3 kom.'); // 2 × 1 + 2 × 0.5
  });

  test('primenjuje čekiranja i dodaje ručne stavke na kraj', () async {
    await addToPlan(recipe: pancakes, weekStart: week, dayIndex: 1, mealType: MealType.dinner, servings: 4);
    await shopping.setChecked(week, 'flour', true);
    await shopping.addManualItem(week, 'Hleb');

    final items = await generate(week);

    expect(items.firstWhere((i) => i.key == 'flour').checked, isTrue);
    expect(items.firstWhere((i) => i.key == 'egg').checked, isFalse);
    expect(items.last.name, 'Hleb');
    expect(items.last.isManual, isTrue);
  });

  test('druga nedelja ima prazan spisak', () async {
    await addToPlan(recipe: pancakes, weekStart: week, dayIndex: 1, mealType: MealType.dinner, servings: 4);
    final items = await generate(DateTime(2026, 12, 28));
    expect(items, isEmpty);
  });
}
