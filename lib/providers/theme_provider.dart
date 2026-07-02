import 'package:flutter/material.dart';
import '../services/hive_service.dart';

/// Manages the app's theme mode (light, dark, or system).
///
/// Persists the user's preference to Hive storage and notifies
/// listeners when the theme changes.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode;

  ThemeProvider() : _themeMode = HiveService.getThemeMode();

  /// The current theme mode.
  ThemeMode get themeMode => _themeMode;

  /// Whether dark mode is currently active (or system is dark).
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Updates the theme mode and persists the preference.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await HiveService.saveThemeMode(mode);
    notifyListeners();
  }

  /// Cycles through theme modes: system → light → dark → system.
  Future<void> toggleTheme() async {
    switch (_themeMode) {
      case ThemeMode.system:
        await setThemeMode(ThemeMode.light);
        break;
      case ThemeMode.light:
        await setThemeMode(ThemeMode.dark);
        break;
      case ThemeMode.dark:
        await setThemeMode(ThemeMode.system);
        break;
    }
  }

  /// Returns a display name for the current theme mode.
  String get themeDisplayName {
    switch (_themeMode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  /// Returns an icon for the current theme mode.
  IconData get themeIcon {
    switch (_themeMode) {
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
    }
  }
}
