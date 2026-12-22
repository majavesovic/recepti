class AppConstants {
  AppConstants._();

  static const appName = 'Recepti i plan obroka';

  /// Javni TheMealDB API sa besplatnim test ključem "1"
  /// (dozvoljen za razvoj i edukativnu upotrebu).
  static const mealDbBaseUrl = 'https://www.themealdb.com/api/json/v1/1/';

  /// TheMealDB ne navodi broj porcija, pa se pretpostavlja da je
  /// svaki recept za 4 osobe. Na osnovu ovoga se skaliraju količine.
  static const baseServings = 4;
  static const minServings = 1;
  static const maxServings = 12;
}
