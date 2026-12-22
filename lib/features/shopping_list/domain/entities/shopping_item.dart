import '../../../recipes/domain/services/measure_parser.dart';

/// Stavka spiska za kupovinu. Nastaje spajanjem istih sastojaka iz svih
/// recepata u nedeljnom planu ili je korisnik doda ručno.
class ShoppingItem {
  const ShoppingItem({
    required this.key,
    required this.name,
    this.amounts = const {},
    this.notes = const [],
    this.recipeNames = const [],
    this.checked = false,
    this.manualId,
  });

  /// Normalizovan ključ sastojka – po njemu se čuva čekiranje.
  final String key;
  final String name;

  /// Zbir količina po jedinici: {"g": 500, "tbsp": 2, "": 3 (komada)}.
  final Map<String, double> amounts;

  /// Mere bez količine ("to taste", "pinch").
  final List<String> notes;

  /// Recepti u kojima se sastojak pojavljuje.
  final List<String> recipeNames;
  final bool checked;

  /// Id ručno dodate stavke, `null` za generisane.
  final int? manualId;

  bool get isManual => manualId != null;

  /// Čitljiv prikaz količine, npr. "1.2 kg + 2 tbsp" ili "3 kom.".
  String get amountLabel {
    final parts = <String>[
      for (final entry in amounts.entries) formatAmount(entry.value, entry.key),
      ...notes,
    ];
    return parts.join(' + ');
  }

  static String formatAmount(double quantity, String unit) {
    if (unit == 'g' && quantity >= 1000) {
      return '${MeasureParser.formatQuantity(quantity / 1000)} kg';
    }
    if (unit == 'ml' && quantity >= 1000) {
      return '${MeasureParser.formatQuantity(quantity / 1000)} l';
    }
    final q = MeasureParser.formatQuantity(quantity);
    return unit.isEmpty ? '$q kom.' : '$q $unit';
  }

  ShoppingItem copyWith({bool? checked}) => ShoppingItem(
        key: key,
        name: name,
        amounts: amounts,
        notes: notes,
        recipeNames: recipeNames,
        checked: checked ?? this.checked,
        manualId: manualId,
      );
}
