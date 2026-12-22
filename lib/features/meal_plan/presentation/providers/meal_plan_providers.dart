import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/utils/week_utils.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../recipes/presentation/providers/recipe_providers.dart';
import '../../../shopping_list/presentation/providers/shopping_list_providers.dart';
import '../../data/datasources/meal_plan_local_data_source.dart';
import '../../data/repositories/meal_plan_repository_impl.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/repositories/meal_plan_repository.dart';
import '../../domain/usecases/add_recipe_to_plan.dart';

final mealPlanRepositoryProvider = Provider<MealPlanRepository>(
  (ref) => MealPlanRepositoryImpl(MealPlanLocalDataSource(ref.watch(databaseProvider))),
);

final addRecipeToPlanProvider = Provider<AddRecipeToPlan>(
  (ref) => AddRecipeToPlan(
    ref.watch(recipeRepositoryProvider),
    ref.watch(mealPlanRepositoryProvider),
  ),
);

/// Izabrana nedelja – deli je ekran plana i spisak za kupovinu.
class SelectedWeekNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => WeekUtils.startOfWeek(DateTime.now());

  void next() => state = WeekUtils.addWeeks(state, 1);

  void previous() => state = WeekUtils.addWeeks(state, -1);

  void goToCurrent() => state = WeekUtils.startOfWeek(DateTime.now());
}

final selectedWeekProvider =
    NotifierProvider<SelectedWeekNotifier, DateTime>(SelectedWeekNotifier.new);

final weekPlanProvider = FutureProvider.autoDispose<List<PlanEntry>>((ref) {
  final week = ref.watch(selectedWeekProvider);
  return ref.watch(mealPlanRepositoryProvider).getWeek(week);
});

/// Akcije nad planom. Posle svake izmene osvežava plan i spisak za kupovinu.
class MealPlanController {
  MealPlanController(this._ref);

  final Ref _ref;

  MealPlanRepository get _repository => _ref.read(mealPlanRepositoryProvider);

  Future<void> addRecipe({
    required Recipe recipe,
    required DateTime weekStart,
    required int dayIndex,
    required MealType mealType,
    required int servings,
  }) async {
    await _ref.read(addRecipeToPlanProvider)(
      recipe: recipe,
      weekStart: weekStart,
      dayIndex: dayIndex,
      mealType: mealType,
      servings: servings,
    );
    _refresh();
  }

  /// Dodaje recept koji je već sačuvan lokalno (npr. favorit).
  Future<void> addCachedRecipe({
    required String recipeId,
    required DateTime weekStart,
    required int dayIndex,
    required MealType mealType,
    required int servings,
  }) async {
    final recipe = await _ref.read(recipeRepositoryProvider).getRecipe(recipeId);
    await addRecipe(
      recipe: recipe,
      weekStart: weekStart,
      dayIndex: dayIndex,
      mealType: mealType,
      servings: servings,
    );
  }

  Future<void> updateServings(int entryId, int servings) async {
    await _repository.updateServings(entryId, servings);
    _refresh();
  }

  Future<void> remove(int entryId) async {
    await _repository.removeEntry(entryId);
    _refresh();
  }

  Future<void> clearWeek(DateTime weekStart) async {
    await _repository.clearWeek(weekStart);
    _refresh();
  }

  void _refresh() {
    _ref.invalidate(weekPlanProvider);
    _ref.invalidate(shoppingListProvider);
  }
}

final mealPlanControllerProvider =
    Provider<MealPlanController>((ref) => MealPlanController(ref));
