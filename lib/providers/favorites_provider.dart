import 'package:flutter/foundation.dart';
import '../models/quote_model.dart';
import '../services/hive_service.dart';

/// Manages the user's favorite quotes with Hive persistence.
///
/// Provides methods to add, remove, and check favorites.
/// Notifies listeners on any change for UI updates.
class FavoritesProvider extends ChangeNotifier {
  List<int> _favoriteIds = [];

  FavoritesProvider() {
    _loadFavorites();
  }

  /// List of favorite quote IDs.
  List<int> get favoriteIds => List.unmodifiable(_favoriteIds);

  /// Number of favorite quotes.
  int get count => _favoriteIds.length;

  /// Whether there are any favorites.
  bool get hasFavorites => _favoriteIds.isNotEmpty;

  /// Loads favorites from Hive storage.
  void _loadFavorites() {
    _favoriteIds = HiveService.getFavorites();
    notifyListeners();
  }

  /// Checks if a quote is in favorites.
  bool isFavorite(int quoteId) {
    return _favoriteIds.contains(quoteId);
  }

  /// Toggles a quote's favorite status.
  /// Returns `true` if the quote was added, `false` if removed.
  Future<bool> toggleFavorite(int quoteId) async {
    if (isFavorite(quoteId)) {
      await removeFavorite(quoteId);
      return false;
    } else {
      await addFavorite(quoteId);
      return true;
    }
  }

  /// Adds a quote to favorites.
  Future<void> addFavorite(int quoteId) async {
    await HiveService.addFavorite(quoteId);
    _favoriteIds = HiveService.getFavorites();
    notifyListeners();
  }

  /// Removes a quote from favorites.
  Future<void> removeFavorite(int quoteId) async {
    await HiveService.removeFavorite(quoteId);
    _favoriteIds = HiveService.getFavorites();
    notifyListeners();
  }

  /// Returns favorite quotes from a full list of quotes.
  List<Quote> getFavoriteQuotes(List<Quote> allQuotes) {
    return allQuotes.where((q) => _favoriteIds.contains(q.id)).toList();
  }

  /// Clears all favorites.
  Future<void> clearAll() async {
    await HiveService.clearFavorites();
    _favoriteIds = [];
    notifyListeners();
  }
}
