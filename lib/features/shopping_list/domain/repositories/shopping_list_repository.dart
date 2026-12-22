import '../entities/shopping_item.dart';

/// Stanje spiska za kupovinu (čekiranja i ručno dodate stavke) po nedelji.
abstract interface class ShoppingListRepository {
  Future<Set<String>> getCheckedKeys(DateTime weekStart);
  Future<void> setChecked(DateTime weekStart, String key, bool checked);
  Future<List<ShoppingItem>> getManualItems(DateTime weekStart);
  Future<void> addManualItem(DateTime weekStart, String name);
  Future<void> setManualChecked(int id, bool checked);
  Future<void> removeManualItem(int id);
  Future<void> resetChecks(DateTime weekStart);
}
