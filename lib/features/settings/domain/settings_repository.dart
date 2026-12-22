/// Izbor teme nezavisan od Flutter-a (domen ne zna za ThemeMode).
enum ThemePreference {
  system('Sistemska'),
  light('Svetla'),
  dark('Tamna');

  const ThemePreference(this.label);
  final String label;
}

abstract interface class SettingsRepository {
  ThemePreference get themePreference;
  Future<void> setThemePreference(ThemePreference value);

  int get defaultServings;
  Future<void> setDefaultServings(int value);
}
