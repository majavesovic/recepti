/// Putanje svih ekrana na jednom mestu.
class AppRoutes {
  AppRoutes._();

  static const recipes = '/recipes';
  static const favorites = '/favorites';
  static const plan = '/plan';
  static const shopping = '/shopping';
  static const settings = '/settings';
  static const recipePattern = '/recipe/:id';

  static String recipe(String id) => '/recipe/$id';
}
