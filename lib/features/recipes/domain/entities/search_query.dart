enum SearchMode {
  name('Naziv'),
  ingredient('Sastojak');

  const SearchMode(this.label);
  final String label;
}

/// Filter po načinu ishrane. TheMealDB ima kategorije "Vegetarian" i "Vegan",
/// pa se filter svodi na presek sa receptima iz tih kategorija.
enum DietFilter {
  all('Sve', []),
  vegetarian('Vegetarijanska', ['Vegetarian', 'Vegan']),
  vegan('Veganska', ['Vegan']);

  const DietFilter(this.label, this.categories);
  final String label;
  final List<String> categories;
}

class SearchQuery {
  const SearchQuery({
    this.text = '',
    this.mode = SearchMode.name,
    this.category,
    this.diet = DietFilter.all,
  });

  final String text;
  final SearchMode mode;
  final String? category;
  final DietFilter diet;

  bool get isEmpty =>
      text.trim().isEmpty && category == null && diet == DietFilter.all;

  SearchQuery copyWith({
    String? text,
    SearchMode? mode,
    String? category,
    bool clearCategory = false,
    DietFilter? diet,
  }) =>
      SearchQuery(
        text: text ?? this.text,
        mode: mode ?? this.mode,
        category: clearCategory ? null : (category ?? this.category),
        diet: diet ?? this.diet,
      );

  @override
  bool operator ==(Object other) =>
      other is SearchQuery &&
      other.text == text &&
      other.mode == mode &&
      other.category == category &&
      other.diet == diet;

  @override
  int get hashCode => Object.hash(text, mode, category, diet);
}
