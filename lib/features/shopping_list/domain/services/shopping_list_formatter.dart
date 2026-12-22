import '../entities/shopping_item.dart';

/// Pravi tekst spiska za deljenje (Viber, WhatsApp, e-pošta...).
class ShoppingListFormatter {
  ShoppingListFormatter._();

  static String toShareText(
    String title,
    List<ShoppingItem> items, {
    bool includeChecked = false,
  }) {
    final visible = includeChecked ? items : items.where((i) => !i.checked).toList();
    final buffer = StringBuffer()..writeln(title);
    if (visible.isEmpty) {
      buffer.writeln('Sve je kupljeno!');
      return buffer.toString().trimRight();
    }
    buffer.writeln();
    for (final item in visible) {
      final mark = item.checked ? '☑' : '☐';
      final amount = item.amountLabel;
      buffer.writeln(amount.isEmpty ? '$mark ${item.name}' : '$mark ${item.name} – $amount');
    }
    return buffer.toString().trimRight();
  }
}
