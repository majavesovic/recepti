import '../../domain/entities/recipe.dart';
import '../../domain/entities/recipe_category.dart';

String? _cleanString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// DTO kompletnog recepta u formatu TheMealDB API-ja.
/// Isti format se koristi i za čuvanje u lokalnoj bazi (kolona `json`).
class MealDto {
  const MealDto({
    required this.id,
    required this.name,
    required this.ingredients,
    this.category,
    this.area,
    this.instructions,
    this.thumb,
    this.tags,
    this.youtube,
    this.source,
  });

  static const maxIngredients = 20;

  final String id;
  final String name;
  final String? category;
  final String? area;
  final String? instructions;
  final String? thumb;
  final String? tags;
  final String? youtube;
  final String? source;
  final List<Ingredient> ingredients;

  factory MealDto.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= maxIngredients; i++) {
      final name = _cleanString(json['strIngredient$i']);
      if (name == null) continue;
      ingredients.add(
        Ingredient(name: name, measure: _cleanString(json['strMeasure$i']) ?? ''),
      );
    }
    return MealDto(
      id: json['idMeal'].toString(),
      name: _cleanString(json['strMeal']) ?? 'Bez naziva',
      category: _cleanString(json['strCategory']),
      area: _cleanString(json['strArea']),
      instructions: _cleanString(json['strInstructions']),
      thumb: _cleanString(json['strMealThumb']),
      tags: _cleanString(json['strTags']),
      youtube: _cleanString(json['strYoutube']),
      source: _cleanString(json['strSource']),
      ingredients: ingredients,
    );
  }

  factory MealDto.fromEntity(Recipe recipe) => MealDto(
        id: recipe.id,
        name: recipe.name,
        category: recipe.category,
        area: recipe.area,
        instructions: recipe.instructions,
        thumb: recipe.thumbUrl,
        tags: recipe.tags.isEmpty ? null : recipe.tags.join(','),
        youtube: recipe.youtubeUrl,
        source: recipe.sourceUrl,
        ingredients: recipe.ingredients,
      );

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strMealThumb': thumb,
      'strTags': tags,
      'strYoutube': youtube,
      'strSource': source,
    };
    final count = ingredients.length > maxIngredients ? maxIngredients : ingredients.length;
    for (var i = 0; i < count; i++) {
      json['strIngredient${i + 1}'] = ingredients[i].name;
      json['strMeasure${i + 1}'] = ingredients[i].measure;
    }
    return json;
  }

  Recipe toEntity() => Recipe(
        id: id,
        name: name,
        category: category,
        area: area,
        instructions: instructions ?? '',
        thumbUrl: thumb,
        tags: (tags ?? '')
            .split(',')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toList(),
        youtubeUrl: youtube,
        sourceUrl: source,
        ingredients: List.unmodifiable(ingredients),
      );
}

/// Skraćeni zapis iz `filter.php` (samo id, naziv i slika).
class MealSummaryDto {
  const MealSummaryDto({required this.id, required this.name, this.thumb});

  final String id;
  final String name;
  final String? thumb;

  factory MealSummaryDto.fromJson(Map<String, dynamic> json) => MealSummaryDto(
        id: json['idMeal'].toString(),
        name: _cleanString(json['strMeal']) ?? 'Bez naziva',
        thumb: _cleanString(json['strMealThumb']),
      );

  RecipeSummary toEntity({String? category}) =>
      RecipeSummary(id: id, name: name, thumbUrl: thumb, category: category);
}

class CategoryDto {
  const CategoryDto({required this.name, this.thumb, this.description});

  final String name;
  final String? thumb;
  final String? description;

  factory CategoryDto.fromJson(Map<String, dynamic> json) => CategoryDto(
        name: _cleanString(json['strCategory']) ?? '',
        thumb: _cleanString(json['strCategoryThumb']),
        description: _cleanString(json['strCategoryDescription']),
      );

  RecipeCategory toEntity() =>
      RecipeCategory(name: name, thumbUrl: thumb, description: description);
}
