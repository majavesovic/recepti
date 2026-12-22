import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/app_database.dart';
import '../network/dio_client.dart';

/// Otvara se u main() i ubrizgava preko ProviderScope.overrides.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider se postavlja u main()'),
);

/// Otvara se u main() i ubrizgava preko ProviderScope.overrides.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider se postavlja u main()'),
);

final dioProvider = Provider<Dio>((ref) => createDio());
