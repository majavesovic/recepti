import 'package:sqflite/sqflite.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/utils/week_utils.dart';
import '../../domain/entities/shopping_item.dart';

class ShoppingLocalDataSource {
  ShoppingLocalDataSource(this._database);

  final AppDatabase _database;

  Database get _db => _database.db;

  Future<Set<String>> getCheckedKeys(DateTime weekStart) async {
    final rows = await _db.query(
      'shopping_state',
      columns: ['item_key'],
      where: 'week_start = ? AND checked = 1',
      whereArgs: [WeekUtils.toKey(weekStart)],
    );
    return rows.map((r) => r['item_key']! as String).toSet();
  }

  Future<void> setChecked(DateTime weekStart, String key, bool checked) async {
    await _db.insert(
      'shopping_state',
      {
        'week_start': WeekUtils.toKey(weekStart),
        'item_key': key,
        'checked': checked ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ShoppingItem>> getManualItems(DateTime weekStart) async {
    final rows = await _db.query(
      'manual_items',
      where: 'week_start = ?',
      whereArgs: [WeekUtils.toKey(weekStart)],
      orderBy: 'id',
    );
    return rows.map((r) {
      final id = r['id']! as int;
      return ShoppingItem(
        key: 'manual_$id',
        name: r['name']! as String,
        checked: (r['checked']! as int) == 1,
        manualId: id,
      );
    }).toList();
  }

  Future<void> addManualItem(DateTime weekStart, String name) async {
    await _db.insert('manual_items', {
      'week_start': WeekUtils.toKey(weekStart),
      'name': name,
      'checked': 0,
    });
  }

  Future<void> setManualChecked(int id, bool checked) async {
    await _db.update(
      'manual_items',
      {'checked': checked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> removeManualItem(int id) async {
    await _db.delete('manual_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> resetChecks(DateTime weekStart) async {
    final key = WeekUtils.toKey(weekStart);
    await _db.transaction((txn) async {
      await txn.delete('shopping_state', where: 'week_start = ?', whereArgs: [key]);
      await txn.update(
        'manual_items',
        {'checked': 0},
        where: 'week_start = ?',
        whereArgs: [key],
      );
    });
  }
}
