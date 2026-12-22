import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/datasources/meal_remote_data_source.dart';
import '../../data/datasources/recipe_local_data_source.dart';
import '../../data/repositories/recipe_repository_impl.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/entities/recipe_category.dart';
import '../../domain/entities/search_query.dart';
import '../../domain/repositories/recipe_repository.dart';

// ---------------------------------------------------------------------------
// Ubrizgavanje zavisnosti
// ---------------------------------------------------------------------------

final mealRemoteDataSourceProvider = Provider<MealRemoteDataSource>(
  (ref) => MealRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final recipeLocalDataSourceProvider = Provider<RecipeLocalDataSource>(
  (ref) => RecipeLocalDataSourceImpl(ref.watch(databaseProvider)),
);

final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => RecipeRepositoryImpl(
    remote: ref.watch(mealRemoteDataSourceProvider),
    local: ref.watch(recipeLocalDataSourceProvider),
  ),
);

// ---------------------------------------------------------------------------
// Pretraga
// ---------------------------------------------------------------------------

class SearchQueryNotifier extends Notifier<SearchQuery> {
  @override
  SearchQuery build() => const SearchQuery();

  void submitText(String text) => state = state.copyWith(text: text.trim());

  void setMode(SearchMode mode) => state = state.copyWith(mode: mode);

  void toggleCategory(String category) => state = state.category == category
      ? state.copyWith(clearCategory: true)
      : state.copyWith(category: category);

  void clearCategory() => state = state.copyWith(clearCategory: true);

  void setDiet(DietFilter diet) => state = state.copyWith(diet: diet);

  void reset() => state = SearchQuery(mode: state.mode);
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, SearchQuery>(SearchQueryNotifier.new);

final searchResultsProvider = FutureProvider.autoDispose<List<RecipeSummary>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ref.watch(recipeRepositoryProvider).search(query);
});

final categoriesProvider = FutureProvider<List<RecipeCategory>>(
  (ref) => ref.watch(recipeRepositoryProvider).getCategories(),
);

final randomRecipeProvider = FutureProvider.autoDispose<Recipe>(
  (ref) => ref.watch(recipeRepositoryProvider).getRandomRecipe(),
);

final recipeDetailProvider = FutureProvider.autoDispose.family<Recipe, String>(
  (ref, id) => ref.watch(recipeRepositoryProvider).getRecipe(id),
);

// ---------------------------------------------------------------------------
// Favoriti
// ---------------------------------------------------------------------------

class FavoritesNotifier extends AsyncNotifier<List<RecipeSummary>> {
  RecipeRepository get _repository => ref.read(recipeRepositoryProvider);

  @override
  Future<List<RecipeSummary>> build() =>
      ref.watch(recipeRepositoryProvider).getFavorites();

  bool isFavorite(String id) =>
      state.valueOrNull?.any((r) => r.id == id) ?? false;

  /// Menja status favorita i vraća novi status.
  Future<bool> toggle(Recipe recipe) async {
    final newValue = !isFavorite(recipe.id);
    await _repository.setFavorite(recipe, newValue);
    state = AsyncData(await _repository.getFavorites());
    return newValue;
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<RecipeSummary>>(
  FavoritesNotifier.new,
);

final isFavoriteProvider = Provider.autoDispose.family<bool, String>(
  (ref, id) =>
      ref.watch(favoritesProvider).valueOrNull?.any((r) => r.id == id) ?? false,
);
