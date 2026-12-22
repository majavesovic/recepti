/// Bira pravilan oblik imenice uz broj na srpskom jeziku.
/// Primer: 1 porcija, 2 porcije, 5 porcija, 21 porcija, 12 porcija.
String pluralSr(int n, String one, String few, String many) {
  final mod10 = n.abs() % 10;
  final mod100 = n.abs() % 100;
  if (mod10 == 1 && mod100 != 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
  return many;
}

String servingsLabel(int n) => '$n ${pluralSr(n, 'porcija', 'porcije', 'porcija')}';

String recipesLabel(int n) => '$n ${pluralSr(n, 'recept', 'recepta', 'recepata')}';
