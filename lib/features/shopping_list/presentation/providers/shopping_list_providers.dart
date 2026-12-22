import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../meal_plan/presentation/providers/meal_plan_providers.dart';
import '../../../recipes/presentation/providers/recipe_providers.dart';
import '../../data/datasources/shopping_local_data_source.dart';
import '../../data/repositories/shopping_list_repository_impl.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../../domain/usecases/generate_shopping_list.dart';

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>(
  (ref) => ShoppingListRepositoryImpl(ShoppingLocalDataSource(ref.watch(databaseProvider))),
);

final generateShoppingListProvider = Provider<GenerateShoppingList>(
  (ref) => GenerateShoppingList(
    plan: ref.watch(mealPlanRepositoryProvider),
    recipes: ref.watch(recipeRepositoryProvider),
    shopping: ref.watch(shoppingListRepositoryProvider),
  ),
);

/// Spisak za izabranu nedelju. Čekiranje se odmah prikazuje (optimistički),
/// a zatim upisuje u bazu.
class ShoppingListNotifier extends AutoDisposeAsyncNotifier<List<ShoppingItem>> {
  ShoppingListRepository get _repository => ref.read(shoppingListRepositoryProvider);

  DateTime get _week => ref.read(selectedWeekProvider);

  @override
  Future<List<ShoppingItem>> build() {
    final week = ref.watch(selectedWeekProvider);
    return ref.watch(generateShoppingListProvider)(week);
  }

  Future<void> toggle(ShoppingItem item) async {
    final newValue = !item.checked;
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData([
        for (final i in current) i.key == item.key ? i.copyWith(checked: newValue) : i,
      ]);
    }
    final manualId = item.manualId;
    if (manualId != null) {
      await _repository.setManualChecked(manualId, newValue);
    } else {
      await _repository.setChecked(_week, item.key, newValue);
    }
  }

  Future<void> addManual(String name) async {
    if (name.trim().isEmpty) return;
    await _repository.addManualItem(_week, name);
    ref.invalidateSelf();
  }

  Future<void> removeManual(ShoppingItem item) async {
    final manualId = item.manualId;
    if (manualId == null) return;
    await _repository.removeManualItem(manualId);
    ref.invalidateSelf();
  }

  Future<void> resetChecks() async {
    await _repository.resetChecks(_week);
    ref.invalidateSelf();
  }
}

final shoppingListProvider =
    AsyncNotifierProvider.autoDispose<ShoppingListNotifier, List<ShoppingItem>>(
  ShoppingListNotifier.new,
);
