/// Rezultat parsiranja mere sastojka, npr. "1 1/2 cups" → 1.5 + "cup".
class ParsedMeasure {
  const ParsedMeasure({this.quantity, this.unit = '', this.note = ''});

  /// Količina; `null` kada mera nema broj ("to taste", "pinch").
  final double? quantity;

  /// Normalizovana jedinica ("g", "kg", "ml", "tsp", "cup"...) ili prazno.
  final String unit;

  /// Ostatak teksta koji nije količina ni jedinica (npr. "large", "to taste").
  final String note;

  bool get hasQuantity => quantity != null;

  ParsedMeasure scaled(double factor) => quantity == null
      ? this
      : ParsedMeasure(quantity: quantity! * factor, unit: unit, note: note);

  String format() {
    final parts = <String>[
      if (quantity != null) MeasureParser.formatQuantity(quantity!),
      if (unit.isNotEmpty) unit,
      if (note.isNotEmpty) note,
    ];
    return parts.join(' ');
  }
}

/// Parsira i skalira mere iz TheMealDB recepata (slobodan tekst na engleskom).
class MeasureParser {
  MeasureParser._();

  static const _unicodeFractions = <String, double>{
    '½': 1 / 2,
    '⅓': 1 / 3,
    '⅔': 2 / 3,
    '¼': 1 / 4,
    '¾': 3 / 4,
    '⅕': 1 / 5,
    '⅛': 1 / 8,
    '⅜': 3 / 8,
    '⅝': 5 / 8,
    '⅞': 7 / 8,
  };

  static const unitAliases = <String, String>{
    'g': 'g', 'gr': 'g', 'gm': 'g', 'gram': 'g', 'grams': 'g', 'grammes': 'g',
    'kg': 'kg', 'kilo': 'kg', 'kilos': 'kg', 'kilogram': 'kg', 'kilograms': 'kg',
    'ml': 'ml', 'millilitre': 'ml', 'millilitres': 'ml', 'milliliter': 'ml', 'milliliters': 'ml',
    'l': 'l', 'litre': 'l', 'litres': 'l', 'liter': 'l', 'liters': 'l',
    'dl': 'dl',
    'tsp': 'tsp', 'tsps': 'tsp', 'teaspoon': 'tsp', 'teaspoons': 'tsp',
    'tbsp': 'tbsp', 'tbsps': 'tbsp', 'tbs': 'tbsp', 'tblsp': 'tbsp', 'tbls': 'tbsp',
    'tablespoon': 'tbsp', 'tablespoons': 'tbsp',
    'cup': 'cup', 'cups': 'cup',
    'oz': 'oz', 'ounce': 'oz', 'ounces': 'oz',
    'lb': 'lb', 'lbs': 'lb', 'pound': 'lb', 'pounds': 'lb',
    'pinch': 'pinch', 'pinches': 'pinch',
    'clove': 'clove', 'cloves': 'clove',
    'can': 'can', 'cans': 'can', 'tin': 'can', 'tins': 'can',
    'slice': 'slice', 'slices': 'slice',
    'piece': 'piece', 'pieces': 'piece',
    'bunch': 'bunch', 'bunches': 'bunch',
    'handful': 'handful', 'handfuls': 'handful',
    'sprig': 'sprig', 'sprigs': 'sprig',
  };

  static final _mixed = RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)');
  static final _fraction = RegExp(r'^(\d+)\s*/\s*(\d+)');
  static final _decimal = RegExp(r'^(\d+(?:\.\d+)?)');
  static final _range = RegExp(r'^\s*(?:-|–|to)\s*(\d+(?:\.\d+)?)');
  static final _word = RegExp(r'^([a-z]+)\.?');
  static final _decimalComma = RegExp(r'(\d),(\d)');

  static ParsedMeasure parse(String raw) {
    var s = raw.trim().toLowerCase().replaceAllMapped(
          _decimalComma,
          (m) => '${m[1]}.${m[2]}',
        );
    if (s.isEmpty) return const ParsedMeasure();

    double? quantity;
    final mixed = _mixed.firstMatch(s);
    final fraction = mixed == null ? _fraction.firstMatch(s) : null;
    if (mixed != null) {
      final denominator = int.parse(mixed[3]!);
      if (denominator != 0) {
        quantity = int.parse(mixed[1]!) + int.parse(mixed[2]!) / denominator;
        s = s.substring(mixed.end);
      }
    } else if (fraction != null) {
      final denominator = int.parse(fraction[2]!);
      if (denominator != 0) {
        quantity = int.parse(fraction[1]!) / denominator;
        s = s.substring(fraction.end);
      }
    } else {
      final decimal = _decimal.firstMatch(s);
      if (decimal != null) {
        quantity = double.parse(decimal[1]!);
        s = s.substring(decimal.end);
      }
    }

    // Unicode razlomak, samostalno ("½ cup") ili posle celog broja ("1½ cup").
    s = s.trimLeft();
    if (s.isNotEmpty && _unicodeFractions.containsKey(s[0])) {
      quantity = (quantity ?? 0) + _unicodeFractions[s[0]]!;
      s = s.substring(1);
    }

    if (quantity == null) {
      return ParsedMeasure(note: raw.trim().toLowerCase());
    }

    // Opseg "2-3 cloves" – uzima se gornja granica.
    final range = _range.firstMatch(s);
    if (range != null) {
      quantity = double.parse(range[1]!);
      s = s.substring(range.end);
    }

    s = s.trim();
    var unit = '';
    final word = _word.firstMatch(s);
    if (word != null && unitAliases.containsKey(word[1])) {
      unit = unitAliases[word[1]]!;
      s = s.substring(word.end).trim();
    }
    return ParsedMeasure(quantity: quantity, unit: unit, note: s);
  }

  /// Formatira količinu čitljivo: 2 → "2", 0.5 → "1/2", 1.75 → "1 3/4", 2.4 → "2.4".
  static String formatQuantity(double q) {
    if ((q - q.roundToDouble()).abs() < 0.01) return q.round().toString();
    final whole = q.floor();
    final frac = q - whole;
    const known = <(double, String)>[
      (0.25, '1/4'),
      (1 / 3, '1/3'),
      (0.5, '1/2'),
      (2 / 3, '2/3'),
      (0.75, '3/4'),
    ];
    if (q < 10) {
      for (final (value, label) in known) {
        if ((frac - value).abs() < 0.02) {
          return whole == 0 ? label : '$whole $label';
        }
      }
    }
    if (q >= 100) return q.round().toString();
    final text = q.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }

  /// Skalira meru za drugi broj porcija. Mere bez količine ostaju iste.
  static String scale(String measure, double factor) {
    if ((factor - 1).abs() < 1e-9) return measure;
    final parsed = parse(measure);
    if (!parsed.hasQuantity) return measure;
    return parsed.scaled(factor).format();
  }
}
