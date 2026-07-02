import 'package:flutter/foundation.dart';
import '../models/quote_model.dart';
import '../services/hive_service.dart';

/// Manages the history of recently viewed quotes.
///
/// Tracks which quotes the user has seen, persisted via Hive.
/// Limited to 50 most recent entries.
class HistoryProvider extends ChangeNotifier {
  List<int> _historyIds = [];

  HistoryProvider() {
    _loadHistory();
  }

  /// List of recently viewed quote IDs (newest first).
  List<int> get historyIds => List.unmodifiable(_historyIds);

  /// Number of history entries.
  int get count => _historyIds.length;

  /// Whether there is any history.
  bool get hasHistory => _historyIds.isNotEmpty;

  /// Loads history from Hive storage.
  void _loadHistory() {
    _historyIds = HiveService.getHistory();
    notifyListeners();
  }

  /// Adds a quote to history.
  Future<void> addToHistory(int quoteId) async {
    await HiveService.addToHistory(quoteId);
    _historyIds = HiveService.getHistory();
    notifyListeners();
  }

  /// Returns history quotes from a full list of quotes.
  List<Quote> getHistoryQuotes(List<Quote> allQuotes) {
    // Preserve order from historyIds (most recent first)
    final quoteMap = {for (var q in allQuotes) q.id: q};
    return _historyIds
        .where((id) => quoteMap.containsKey(id))
        .map((id) => quoteMap[id]!)
        .toList();
  }

  /// Clears all history.
  Future<void> clearAll() async {
    await HiveService.clearHistory();
    _historyIds = [];
    notifyListeners();
  }
}
