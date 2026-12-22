import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Lokalna relaciona baza (SQLite preko sqflite).
///
/// Tabele:
/// * `recipes`        – keš recepata (favoriti i recepti iz plana), radi bez mreže
/// * `plan_entries`   – nedeljni plan obroka (nedelja, dan, obrok, recept, porcije)
/// * `shopping_state` – čekirane stavke generisanog spiska za kupovinu
/// * `manual_items`   – stavke koje je korisnik sam dodao na spisak
class AppDatabase {
  AppDatabase(this.db);

  final Database db;

  static const fileName = 'recepti_plan.db';
  static const schemaVersion = 1;

  static Future<AppDatabase> open() async {
    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, fileName),
      version: schemaVersion,
      onCreate: _onCreate,
    );
    return AppDatabase(db);
  }

  static Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT,
        area TEXT,
        thumb TEXT,
        json TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        favorited_at INTEGER,
        updated_at INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE plan_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        week_start TEXT NOT NULL,
        day INTEGER NOT NULL,
        meal_type INTEGER NOT NULL,
        recipe_id TEXT NOT NULL,
        servings INTEGER NOT NULL
      )
    ''');
    batch.execute('CREATE INDEX idx_plan_week ON plan_entries(week_start)');
    batch.execute('''
      CREATE TABLE shopping_state (
        week_start TEXT NOT NULL,
        item_key TEXT NOT NULL,
        checked INTEGER NOT NULL,
        PRIMARY KEY (week_start, item_key)
      )
    ''');
    batch.execute('''
      CREATE TABLE manual_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        week_start TEXT NOT NULL,
        name TEXT NOT NULL,
        checked INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await batch.commit(noResult: true);
  }
}
