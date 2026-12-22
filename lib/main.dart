import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/db/db_factory.dart';
import 'core/di/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Na webu SQLite radi preko WebAssembly-ja (IndexedDB); na Androidu ništa ne menja.
  configureDatabaseFactory();

  // Resursi koji se otvaraju jednom i ubrizgavaju kroz Riverpod.
  final database = await AppDatabase.open();
  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const RecipesApp(),
    ),
  );
}
