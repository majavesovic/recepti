import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../datasources/shopping_local_data_source.dart';

class ShoppingListRepositoryImpl implements ShoppingListRepository {
  ShoppingListRepositoryImpl(this._local);

  final ShoppingLocalDataSource _local;

  @override
  Future<Set<String>> getCheckedKeys(DateTime weekStart) =>
      _local.getCheckedKeys(weekStart);

  @override
  Future<void> setChecked(DateTime weekStart, String key, bool checked) =>
      _local.setChecked(weekStart, key, checked);

  @override
  Future<List<ShoppingItem>> getManualItems(DateTime weekStart) =>
      _local.getManualItems(weekStart);

  @override
  Future<void> addManualItem(DateTime weekStart, String name) =>
      _local.addManualItem(weekStart, name.trim());

  @override
  Future<void> setManualChecked(int id, bool checked) =>
      _local.setManualChecked(id, checked);

  @override
  Future<void> removeManualItem(int id) => _local.removeManualItem(id);

  @override
  Future<void> resetChecks(DateTime weekStart) => _local.resetChecks(weekStart);
}
