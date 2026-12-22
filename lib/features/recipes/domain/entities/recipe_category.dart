class RecipeCategory {
  const RecipeCategory({required this.name, this.thumbUrl, this.description});

  /// Naziv kategorije onako kako ga vraća API (npr. "Seafood").
  final String name;
  final String? thumbUrl;
  final String? description;
}
