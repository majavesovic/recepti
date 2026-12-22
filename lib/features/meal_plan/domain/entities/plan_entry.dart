enum MealType {
  breakfast('Doručak'),
  lunch('Ručak'),
  dinner('Večera');

  const MealType(this.label);
  final String label;
}

/// Jedan obrok u nedeljnom planu.
class PlanEntry {
  const PlanEntry({
    this.id,
    required this.weekStart,
    required this.dayIndex,
    required this.mealType,
    required this.recipeId,
    required this.servings,
    this.recipeName = '',
    this.thumbUrl,
  });

  final int? id;

  /// Ponedeljak nedelje kojoj obrok pripada.
  final DateTime weekStart;

  /// 0 = ponedeljak ... 6 = nedelja.
  final int dayIndex;
  final MealType mealType;
  final String recipeId;
  final int servings;

  /// Popunjava se iz keša recepata pri čitanju plana.
  final String recipeName;
  final String? thumbUrl;
}
