import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/settings_repository_impl.dart';
import '../../domain/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(ref.watch(sharedPreferencesProvider)),
);

class ThemePreferenceNotifier extends Notifier<ThemePreference> {
  @override
  ThemePreference build() => ref.watch(settingsRepositoryProvider).themePreference;

  Future<void> change(ThemePreference value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setThemePreference(value);
  }
}

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceNotifier, ThemePreference>(ThemePreferenceNotifier.new);

final themeModeProvider = Provider<ThemeMode>(
  (ref) => switch (ref.watch(themePreferenceProvider)) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  },
);

class DefaultServingsNotifier extends Notifier<int> {
  @override
  int build() => ref.watch(settingsRepositoryProvider).defaultServings;

  Future<void> change(int value) async {
    state = value;
    await ref.read(settingsRepositoryProvider).setDefaultServings(value);
  }
}

final defaultServingsProvider =
    NotifierProvider<DefaultServingsNotifier, int>(DefaultServingsNotifier.new);
