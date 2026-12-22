import 'package:sqflite/sqflite.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/utils/week_utils.dart';
import '../../domain/entities/plan_entry.dart';

class MealPlanLocalDataSource {
  MealPlanLocalDataSource(this._database);

  final AppDatabase _database;

  Database get _db => _database.db;

  Future<List<PlanEntry>> getWeek(DateTime weekStart) async {
    final rows = await _db.rawQuery(
      '''
      SELECT p.id, p.day, p.meal_type, p.recipe_id, p.servings, r.name, r.thumb
      FROM plan_entries p
      LEFT JOIN recipes r ON r.id = p.recipe_id
      WHERE p.week_start = ?
      ORDER BY p.day, p.meal_type, p.id
      ''',
      [WeekUtils.toKey(weekStart)],
    );
    return rows.map((row) {
      final mealIndex = row['meal_type']! as int;
      return PlanEntry(
        id: row['id']! as int,
        weekStart: weekStart,
        dayIndex: row['day']! as int,
        mealType: mealIndex >= 0 && mealIndex < MealType.values.length
            ? MealType.values[mealIndex]
            : MealType.lunch,
        recipeId: row['recipe_id']! as String,
        servings: row['servings']! as int,
        recipeName: (row['name'] as String?) ?? 'Recept',
        thumbUrl: row['thumb'] as String?,
      );
    }).toList();
  }

  Future<void> insert(PlanEntry entry) async {
    await _db.insert('plan_entries', {
      'week_start': WeekUtils.toKey(entry.weekStart),
      'day': entry.dayIndex,
      'meal_type': entry.mealType.index,
      'recipe_id': entry.recipeId,
      'servings': entry.servings,
    });
  }

  Future<void> updateServings(int id, int servings) async {
    await _db.update(
      'plan_entries',
      {'servings': servings},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    await _db.delete('plan_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteWeek(DateTime weekStart) async {
    final key = WeekUtils.toKey(weekStart);
    await _db.transaction((txn) async {
      await txn.delete('plan_entries', where: 'week_start = ?', whereArgs: [key]);
      await txn.delete('shopping_state', where: 'week_start = ?', whereArgs: [key]);
    });
  }
}
