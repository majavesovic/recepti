import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/core/error/failures.dart';
import 'package:recepti_plan/features/recipes/data/datasources/meal_remote_data_source.dart';
import 'package:recepti_plan/features/recipes/data/datasources/recipe_local_data_source.dart';
import 'package:recepti_plan/features/recipes/data/models/meal_dto.dart';
import 'package:recepti_plan/features/recipes/data/repositories/recipe_repository_impl.dart';
import 'package:recepti_plan/features/recipes/domain/entities/recipe.dart';
import 'package:recepti_plan/features/recipes/domain/entities/search_query.dart';

MealDto meal(String id, String name, String category) => MealDto(
      id: id,
      name: name,
      category: category,
      ingredients: const [Ingredient(name: 'Salt', measure: 'pinch')],
    );

class FakeRemote implements MealRemoteDataSource {
  int lookupCalls = 0;
  bool offline = false;

  final byName = [
    meal('1', 'Veggie Pasta', 'Vegetarian'),
    meal('2', 'Beef Pasta', 'Beef'),
    meal('3', 'Vegan Pasta', 'Vegan'),
  ];

  final byCategory = <String, List<MealSummaryDto>>{
    'Vegetarian': const [MealSummaryDto(id: '1', name: 'Veggie Pasta')],
    'Vegan': const [MealSummaryDto(id: '3', name: 'Vegan Pasta')],
    'Beef': const [MealSummaryDto(id: '2', name: 'Beef Pasta')],
  };

  void _checkNetwork() {
    if (offline) throw const NetworkFailure();
  }

  @override
  Future<List<MealDto>> searchByName(String name) async {
    _checkNetwork();
    return byName;
  }

  @override
  Future<List<MealSummaryDto>> filterByIngredient(String ingredient) async {
    _checkNetwork();
    return const [
      MealSummaryDto(id: '1', name: 'Veggie Pasta'),
      MealSummaryDto(id: '2', name: 'Beef Pasta'),
    ];
  }

  @override
  Future<List<MealSummaryDto>> filterByCategory(String category) async {
    _checkNetwork();
    return byCategory[category] ?? const [];
  }

  @override
  Future<MealDto?> lookup(String id) async {
    _checkNetwork();
    lookupCalls++;
    final matches = byName.where((m) => m.id == id).toList();
    return matches.isEmpty ? null : matches.first;
  }

  @override
  Future<MealDto?> random() async => byName.first;

  @override
  Future<List<CategoryDto>> categories() async => const [];
}

class FakeLocal implements RecipeLocalDataSource {
  final Map<String, Recipe> recipes = {};
  final Set<String> favoriteIds = {};

  @override
  Future<void> upsert(Recipe recipe, {bool? favorite}) async {
    recipes[recipe.id] = recipe;
    if (favorite == true) favoriteIds.add(recipe.id);
    if (favorite == false) favoriteIds.remove(recipe.id);
  }

  @override
  Future<Recipe?> get(String id) async => recipes[id];

  @override
  Future<List<RecipeSummary>> favorites() async =>
      [for (final id in favoriteIds) recipes[id]!.toSummary()];

  @override
  Future<void> setFavorite(String id, bool favorite) async =>
      favorite ? favoriteIds.add(id) : favoriteIds.remove(id);
}

void main() {
  late FakeRemote remote;
  late FakeLocal local;
  late RecipeRepositoryImpl repository;

  setUp(() {
    remote = FakeRemote();
    local = FakeLocal();
    repository = RecipeRepositoryImpl(remote: remote, local: local);
  });

  group('pretraga', () {
    test('po nazivu sa filterom vegetarijanske ishrane (uključuje vegansku)', () async {
      final results = await repository.search(
        const SearchQuery(text: 'pasta', diet: DietFilter.vegetarian),
      );
      expect(results.map((r) => r.id), ['1', '3']);
    });

    test('po sastojku u preseku sa kategorijom', () async {
      final results = await repository.search(
        const SearchQuery(text: 'tomato', mode: SearchMode.ingredient, category: 'Beef'),
      );
      expect(results.map((r) => r.id), ['2']);
    });

    test('prazan upit ne zove API', () async {
      remote.offline = true;
      expect(await repository.search(const SearchQuery()), isEmpty);
    });
  });

  group('favoriti bez mreže', () {
    test('omiljeni recept se čita lokalno, bez poziva API-ja', () async {
      final recipe = meal('1', 'Veggie Pasta', 'Vegetarian').toEntity();
      await repository.setFavorite(recipe, true);
      remote.offline = true;

      final loaded = await repository.getRecipe('1');

      expect(loaded.name, 'Veggie Pasta');
      expect(remote.lookupCalls, 0);
      expect((await repository.getFavorites()).single.id, '1');
    });

    test('uklanjanje iz favorita ostavlja recept u kešu (zbog plana)', () async {
      final recipe = meal('1', 'Veggie Pasta', 'Vegetarian').toEntity();
      await repository.setFavorite(recipe, true);
      await repository.setFavorite(recipe, false);

      expect(await repository.getFavorites(), isEmpty);
      expect(await repository.getCachedRecipe('1'), isNotNull);
    });

    test('nesačuvan recept bez mreže vraća NetworkFailure', () async {
      remote.offline = true;
      await expectLater(repository.getRecipe('2'), throwsA(isA<NetworkFailure>()));
    });

    test('nepostojeći recept vraća NotFoundFailure', () async {
      await expectLater(repository.getRecipe('999'), throwsA(isA<NotFoundFailure>()));
    });
  });
}
