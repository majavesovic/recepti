import '../services/instruction_parser.dart';

/// Sastojak recepta: naziv i mera kako je navedena u izvoru (npr. "200g").
class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;

  @override
  bool operator ==(Object other) =>
      other is Ingredient && other.name == name && other.measure == measure;

  @override
  int get hashCode => Object.hash(name, measure);

  @override
  String toString() => 'Ingredient($name, $measure)';
}

/// Skraćeni prikaz recepta za liste i mreže rezultata.
class RecipeSummary {
  const RecipeSummary({
    required this.id,
    required this.name,
    this.thumbUrl,
    this.category,
    this.area,
  });

  final String id;
  final String name;
  final String? thumbUrl;
  final String? category;
  final String? area;

  @override
  bool operator ==(Object other) =>
      other is RecipeSummary &&
      other.id == id &&
      other.name == name &&
      other.thumbUrl == thumbUrl &&
      other.category == category &&
      other.area == area;

  @override
  int get hashCode => Object.hash(id, name, thumbUrl, category, area);
}

/// Kompletan recept.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    this.category,
    this.area,
    this.instructions = '',
    this.thumbUrl,
    this.tags = const [],
    this.youtubeUrl,
    this.sourceUrl,
  });

  final String id;
  final String name;
  final String? category;
  final String? area;
  final String instructions;
  final String? thumbUrl;
  final List<String> tags;
  final String? youtubeUrl;
  final String? sourceUrl;
  final List<Ingredient> ingredients;

  /// Uputstvo podeljeno na numerisane korake.
  List<String> get steps => InstructionParser.split(instructions);

  RecipeSummary toSummary() => RecipeSummary(
        id: id,
        name: name,
        thumbUrl: thumbUrl,
        category: category,
        area: area,
      );
}
