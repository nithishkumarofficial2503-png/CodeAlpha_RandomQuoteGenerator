import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/material.dart';

/// Service for managing local storage with Hive.
///
/// Handles persistence for favorites, quote history, and theme settings.
/// Uses separate Hive boxes for each concern.
class HiveService {
  static const String _favoritesBox = 'favorites';
  static const String _historyBox = 'history';
  static const String _settingsBox = 'settings';

  // Settings keys
  static const String _themeKey = 'theme_mode';

  /// Initializes Hive and opens all required boxes.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<List>(_favoritesBox);
    await Hive.openBox<List>(_historyBox);
    await Hive.openBox(_settingsBox);
  }

  // ──────────────────────────────────────────
  //  FAVORITES
  // ──────────────────────────────────────────

  /// Returns the list of favorite quote IDs.
  static List<int> getFavorites() {
    final box = Hive.box<List>(_favoritesBox);
    final List? stored = box.get('ids');
    if (stored == null) return [];
    return stored.cast<int>();
  }

  /// Adds a quote ID to favorites.
  static Future<void> addFavorite(int quoteId) async {
    final box = Hive.box<List>(_favoritesBox);
    final favorites = getFavorites();
    if (!favorites.contains(quoteId)) {
      favorites.add(quoteId);
      await box.put('ids', favorites);
    }
  }

  /// Removes a quote ID from favorites.
  static Future<void> removeFavorite(int quoteId) async {
    final box = Hive.box<List>(_favoritesBox);
    final favorites = getFavorites();
    favorites.remove(quoteId);
    await box.put('ids', favorites);
  }

  /// Checks if a quote ID is in favorites.
  static bool isFavorite(int quoteId) {
    return getFavorites().contains(quoteId);
  }

  /// Clears all favorites.
  static Future<void> clearFavorites() async {
    final box = Hive.box<List>(_favoritesBox);
    await box.put('ids', <int>[]);
  }

  // ──────────────────────────────────────────
  //  HISTORY
  // ──────────────────────────────────────────

  /// Returns the list of recently viewed quote IDs (newest first).
  static List<int> getHistory() {
    final box = Hive.box<List>(_historyBox);
    final List? stored = box.get('ids');
    if (stored == null) return [];
    return stored.cast<int>();
  }

  /// Adds a quote ID to history. Limits history to 50 items.
  /// Moves existing entries to the top instead of duplicating.
  static Future<void> addToHistory(int quoteId) async {
    final box = Hive.box<List>(_historyBox);
    final history = getHistory();

    // Remove if already exists (to move to top)
    history.remove(quoteId);

    // Add to beginning (most recent first)
    history.insert(0, quoteId);

    // Limit to 50 items
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }

    await box.put('ids', history);
  }

  /// Clears all history.
  static Future<void> clearHistory() async {
    final box = Hive.box<List>(_historyBox);
    await box.put('ids', <int>[]);
  }

  // ──────────────────────────────────────────
  //  SETTINGS
  // ──────────────────────────────────────────

  /// Saves the theme mode preference.
  static Future<void> saveThemeMode(ThemeMode mode) async {
    final box = Hive.box(_settingsBox);
    await box.put(_themeKey, mode.index);
  }

  /// Retrieves the saved theme mode. Defaults to [ThemeMode.system].
  static ThemeMode getThemeMode() {
    final box = Hive.box(_settingsBox);
    final index = box.get(_themeKey, defaultValue: ThemeMode.system.index);
    return ThemeMode.values[index as int];
  }
}
