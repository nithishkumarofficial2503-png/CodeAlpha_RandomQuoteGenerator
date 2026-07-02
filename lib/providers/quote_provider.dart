import 'package:flutter/foundation.dart';
import '../models/quote_model.dart';
import '../services/quote_service.dart';

/// Manages the current quote state and provides quote operations.
///
/// Handles loading quotes, random selection, daily quote,
/// category filtering, and search functionality.
class QuoteProvider extends ChangeNotifier {
  final QuoteService _quoteService = QuoteService();

  Quote? _currentQuote;
  Quote? _quoteOfTheDay;
  bool _isLoading = true;
  String? _selectedCategory;
  List<Quote> _filteredQuotes = [];
  List<Quote> _searchResults = [];

  // ── Getters ──

  Quote? get currentQuote => _currentQuote;
  Quote? get quoteOfTheDay => _quoteOfTheDay;
  bool get isLoading => _isLoading;
  String? get selectedCategory => _selectedCategory;
  List<Quote> get filteredQuotes => _filteredQuotes;
  List<Quote> get searchResults => _searchResults;
  List<Quote> get allQuotes => _quoteService.allQuotes;
  List<String> get categories => _quoteService.categories;

  /// Initializes the provider by loading quotes and selecting initial values.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    await _quoteService.loadQuotes();
    _currentQuote = _quoteService.getRandomQuote();
    _quoteOfTheDay = _quoteService.getQuoteOfTheDay();

    _isLoading = false;
    notifyListeners();
  }

  /// Selects a new random quote, avoiding the current one.
  void getNewQuote() {
    _currentQuote = _quoteService.getRandomQuote();
    notifyListeners();
  }

  /// Sets a specific quote as the current quote.
  void setCurrentQuote(Quote quote) {
    _currentQuote = quote;
    notifyListeners();
  }

  /// Filters quotes by category.
  void filterByCategory(String category) {
    _selectedCategory = category;
    _filteredQuotes = _quoteService.getQuotesByCategory(category);
    notifyListeners();
  }

  /// Clears the category filter.
  void clearCategoryFilter() {
    _selectedCategory = null;
    _filteredQuotes = [];
    notifyListeners();
  }

  /// Searches quotes by text or author.
  void searchQuotes(String query) {
    _searchResults = _quoteService.searchQuotes(query);
    notifyListeners();
  }

  /// Returns the number of quotes in a category.
  int getQuoteCount(String category) {
    return _quoteService.getQuoteCount(category);
  }

  /// Gets a quote by its ID. Returns null if not found.
  Quote? getQuoteById(int id) {
    try {
      return _quoteService.allQuotes.firstWhere((q) => q.id == id);
    } catch (_) {
      return null;
    }
  }
}
