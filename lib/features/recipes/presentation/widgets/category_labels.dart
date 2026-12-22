/// Prevod naziva kategorija iz TheMealDB-a (API je na engleskom).
const _categoryLabels = <String, String>{
  'Beef': 'Govedina',
  'Breakfast': 'Doručak',
  'Chicken': 'Piletina',
  'Dessert': 'Dezerti',
  'Goat': 'Jaretina',
  'Lamb': 'Jagnjetina',
  'Miscellaneous': 'Razno',
  'Pasta': 'Testenine',
  'Pork': 'Svinjetina',
  'Seafood': 'Morski plodovi',
  'Side': 'Prilozi',
  'Starter': 'Predjela',
  'Vegan': 'Veganski',
  'Vegetarian': 'Vegetarijanski',
};

String categoryLabel(String category) => _categoryLabels[category] ?? category;
