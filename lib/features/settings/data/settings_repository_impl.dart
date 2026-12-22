import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../domain/settings_repository.dart';

/// Podešavanja se čuvaju u shared_preferences.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  static const _themeKey = 'theme_preference';
  static const _servingsKey = 'default_servings';

  @override
  ThemePreference get themePreference {
    final name = _prefs.getString(_themeKey);
    return ThemePreference.values.firstWhere(
      (p) => p.name == name,
      orElse: () => ThemePreference.system,
    );
  }

  @override
  Future<void> setThemePreference(ThemePreference value) =>
      _prefs.setString(_themeKey, value.name);

  @override
  int get defaultServings {
    final value = _prefs.getInt(_servingsKey) ?? AppConstants.baseServings;
    if (value < AppConstants.minServings) return AppConstants.minServings;
    if (value > AppConstants.maxServings) return AppConstants.maxServings;
    return value;
  }

  @override
  Future<void> setDefaultServings(int value) => _prefs.setInt(_servingsKey, value);
}
