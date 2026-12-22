import '../../../../core/error/failures.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/entities/recipe_category.dart';
import '../../domain/entities/search_query.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/meal_remote_data_source.dart';
import '../datasources/recipe_local_data_source.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  RecipeRepositoryImpl({
    required MealRemoteDataSource remote,
    required RecipeLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final MealRemoteDataSource _remote;
  final RecipeLocalDataSource _local;

  /// Keš id-jeva po kategoriji (za filtere) – kategorije se retko menjaju.
  final Map<String, Set<String>> _categoryIds = {};
  List<RecipeCategory>? _categories;

  @override
  Future<List<RecipeSummary>> search(SearchQuery query) async {
    final text = query.text.trim();
    List<RecipeSummary> results;

    if (text.isNotEmpty && query.mode == SearchMode.name) {
      final meals = await _remote.searchByName(text);
      results = meals.map((m) => m.toEntity().toSummary()).toList();
      if (query.category != null) {
        results = results.where((r) => r.category == query.category).toList();
      }
      if (query.diet != DietFilter.all) {
        results = results
            .where((r) => query.diet.categories.contains(r.category))
            .toList();
      }
      return results;
    }

    if (text.isNotEmpty) {
      final meals = await _remote.filterByIngredient(text);
      results = meals.map((m) => m.toEntity(category: query.category)).toList();
      if (query.category != null) {
        final ids = await _idsForCategories([query.category!]);
        results = results.where((r) => ids.contains(r.id)).toList();
      }
    } else if (query.category != null) {
      final meals = await _remote.filterByCategory(query.category!);
      results = meals.map((m) => m.toEntity(category: query.category)).toList();
    } else if (query.diet != DietFilter.all) {
      results = [];
      for (final category in query.diet.categories) {
        final meals = await _remote.filterByCategory(category);
        results.addAll(meals.map((m) => m.toEntity(category: category)));
      }
      return results;
    } else {
      return const [];
    }

    if (query.diet != DietFilter.all) {
      final ids = await _idsForCategories(query.diet.categories);
      results = results.where((r) => ids.contains(r.id)).toList();
    }
    return results;
  }

  Future<Set<String>> _idsForCategories(List<String> categories) async {
    final ids = <String>{};
    for (final category in categories) {
      final cached = _categoryIds[category];
      if (cached != null) {
        ids.addAll(cached);
        continue;
      }
      final meals = await _remote.filterByCategory(category);
      final set = meals.map((m) => m.id).toSet();
      _categoryIds[category] = set;
      ids.addAll(set);
    }
    return ids;
  }

  @override
  Future<List<RecipeCategory>> getCategories() async {
    final cached = _categories;
    if (cached != null) return cached;
    final categories =
        (await _remote.categories()).map((c) => c.toEntity()).toList();
    _categories = categories;
    return categories;
  }

  @override
  Future<Recipe> getRecipe(String id) async {
    final cached = await _local.get(id);
    if (cached != null) return cached;
    final dto = await _remote.lookup(id);
    if (dto == null) throw const NotFoundFailure();
    return dto.toEntity();
  }

  @override
  Future<Recipe> getRandomRecipe() async {
    final dto = await _remote.random();
    if (dto == null) throw const NotFoundFailure();
    return dto.toEntity();
  }

  @override
  Future<List<RecipeSummary>> getFavorites() => _local.favorites();

  @override
  Future<void> setFavorite(Recipe recipe, bool favorite) async {
    if (favorite) {
      await _local.upsert(recipe, favorite: true);
    } else {
      // Recept ostaje u kešu jer može biti deo plana obroka.
      await _local.setFavorite(recipe.id, false);
    }
  }

  @override
  Future<void> cacheRecipe(Recipe recipe) => _local.upsert(recipe);

  @override
  Future<Recipe?> getCachedRecipe(String id) => _local.get(id);
}
