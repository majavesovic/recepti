import 'package:flutter_test/flutter_test.dart';
import 'package:recepti_plan/features/recipes/data/models/meal_dto.dart';
import 'package:recepti_plan/features/recipes/domain/entities/recipe.dart';

void main() {
  final json = <String, dynamic>{
    'idMeal': '52772',
    'strMeal': 'Teriyaki Chicken Casserole',
    'strCategory': 'Chicken',
    'strArea': 'Japanese',
    'strInstructions': 'Preheat oven. Cook rice.',
    'strMealThumb': 'https://www.themealdb.com/images/media/meals/x.jpg',
    'strTags': 'Meat, Casserole',
    'strYoutube': '',
    'strIngredient1': 'soy sauce',
    'strMeasure1': '3/4 cup',
    'strIngredient2': 'water',
    'strMeasure2': '1/2 cup',
    'strIngredient3': 'brown sugar',
    'strMeasure3': ' 1/4 cup ',
    'strIngredient4': '',
    'strMeasure4': '',
    'strIngredient5': null,
    'strMeasure5': null,
  };

  test('fromJson čita samo popunjene sastojke i čisti razmake', () {
    final recipe = MealDto.fromJson(json).toEntity();
    expect(recipe.id, '52772');
    expect(recipe.ingredients, const [
      Ingredient(name: 'soy sauce', measure: '3/4 cup'),
      Ingredient(name: 'water', measure: '1/2 cup'),
      Ingredient(name: 'brown sugar', measure: '1/4 cup'),
    ]);
    expect(recipe.tags, ['Meat', 'Casserole']);
    expect(recipe.youtubeUrl, isNull, reason: 'prazan string postaje null');
  });

  test('toJson → fromJson čuva recept (za lokalni keš)', () {
    final original = MealDto.fromJson(json).toEntity();
    final restored = MealDto.fromJson(MealDto.fromEntity(original).toJson()).toEntity();
    expect(restored.name, original.name);
    expect(restored.category, original.category);
    expect(restored.ingredients, original.ingredients);
    expect(restored.tags, original.tags);
  });

  test('MealSummaryDto sa filter.php', () {
    final summary = MealSummaryDto.fromJson(const {
      'idMeal': 1,
      'strMeal': 'Pancakes',
      'strMealThumb': 'https://example.com/p.jpg',
    }).toEntity(category: 'Dessert');
    expect(summary.id, '1');
    expect(summary.category, 'Dessert');
  });
}
