import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/entities/recipe.dart';
import '../models/meal_dto.dart';

/// Lokalni keš recepata u SQLite bazi. Ovde se čuvaju favoriti i recepti
/// iz nedeljnog plana, pa su dostupni bez mreže.
abstract interface class RecipeLocalDataSource {
  /// Upisuje ili osvežava recept, ne menjajući oznaku favorita
  /// (osim ako je [favorite] zadat).
  Future<void> upsert(Recipe recipe, {bool? favorite});
  Future<Recipe?> get(String id);
  Future<List<RecipeSummary>> favorites();
  Future<void> setFavorite(String id, bool favorite);
}

class RecipeLocalDataSourceImpl implements RecipeLocalDataSource {
  RecipeLocalDataSourceImpl(this._database);

  final AppDatabase _database;

  Database get _db => _database.db;

  @override
  Future<void> upsert(Recipe recipe, {bool? favorite}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final values = <String, Object?>{
      'name': recipe.name,
      'category': recipe.category,
      'area': recipe.area,
      'thumb': recipe.thumbUrl,
      'json': jsonEncode(MealDto.fromEntity(recipe).toJson()),
      'updated_at': now,
      if (favorite != null) 'is_favorite': favorite ? 1 : 0,
      if (favorite != null) 'favorited_at': favorite ? now : null,
    };
    await _db.transaction((txn) async {
      final updated = await txn.update(
        'recipes',
        values,
        where: 'id = ?',
        whereArgs: [recipe.id],
      );
      if (updated == 0) {
        await txn.insert('recipes', {
          'id': recipe.id,
          'is_favorite': 0,
          ...values,
        });
      }
    });
  }

  @override
  Future<Recipe?> get(String id) async {
    final rows = await _db.query(
      'recipes',
      columns: ['json'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final json = jsonDecode(rows.first['json']! as String) as Map<String, dynamic>;
    return MealDto.fromJson(json).toEntity();
  }

  @override
  Future<List<RecipeSummary>> favorites() async {
    final rows = await _db.query(
      'recipes',
      columns: ['id', 'name', 'thumb', 'category', 'area'],
      where: 'is_favorite = 1',
      orderBy: 'favorited_at DESC',
    );
    return rows
        .map(
          (r) => RecipeSummary(
            id: r['id']! as String,
            name: r['name']! as String,
            thumbUrl: r['thumb'] as String?,
            category: r['category'] as String?,
            area: r['area'] as String?,
          ),
        )
        .toList();
  }

  @override
  Future<void> setFavorite(String id, bool favorite) async {
    await _db.update(
      'recipes',
      {
        'is_favorite': favorite ? 1 : 0,
        'favorited_at': favorite ? DateTime.now().millisecondsSinceEpoch : null,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
