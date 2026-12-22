import '../entities/recipe.dart';
import '../entities/recipe_category.dart';
import '../entities/search_query.dart';

/// Jedina tačka kroz koju prezentacija dolazi do recepata.
abstract interface class RecipeRepository {
  /// Pretraga po nazivu ili sastojku, uz filtere kategorije i ishrane.
  Future<List<RecipeSummary>> search(SearchQuery query);

  Future<List<RecipeCategory>> getCategories();

  /// Detalji recepta – prvo iz lokalnog keša (radi bez mreže), pa sa API-ja.
  Future<Recipe> getRecipe(String id);

  Future<Recipe> getRandomRecipe();

  Future<List<RecipeSummary>> getFavorites();

  /// Dodaje ili uklanja recept iz favorita (favorit se čuva ceo, za rad bez mreže).
  Future<void> setFavorite(Recipe recipe, bool favorite);

  /// Čuva recept lokalno (npr. kada se doda u plan).
  Future<void> cacheRecipe(Recipe recipe);

  /// Recept iz lokalnog keša ili `null`.
  Future<Recipe?> getCachedRecipe(String id);
}
