import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;
import '../models/quote_model.dart';

/// Service responsible for loading, filtering, and selecting quotes.
///
/// Loads all quotes from the bundled JSON asset and provides methods
/// for random selection, category filtering, search, and daily quote.
class QuoteService {
  List<Quote> _allQuotes = [];
  final Random _random = Random();
  int? _lastQuoteId;

  /// All loaded quotes.
  List<Quote> get allQuotes => List.unmodifiable(_allQuotes);

  /// Available categories derived from the loaded quotes.
  List<String> get categories {
    final cats = _allQuotes.map((q) => q.category).toSet().toList();
    cats.sort();
    return cats;
  }

  /// Loads quotes from the bundled JSON asset file.
  Future<void> loadQuotes() async {
    final jsonString = await rootBundle.loadString('assets/data/quotes.json');
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    _allQuotes = jsonList
        .map((item) => Quote.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Returns a random quote, avoiding the previously returned quote.
  Quote getRandomQuote() {
    if (_allQuotes.isEmpty) {
      return const Quote(
        id: 0,
        quote: 'No quotes available.',
        author: 'System',
        category: 'general',
      );
    }

    if (_allQuotes.length == 1) return _allQuotes.first;

    Quote selected;
    do {
      selected = _allQuotes[_random.nextInt(_allQuotes.length)];
    } while (selected.id == _lastQuoteId);

    _lastQuoteId = selected.id;
    return selected;
  }

  /// Returns a deterministic "Quote of the Day" based on the current date.
  ///
  /// Uses a hash of the date to select a consistent quote for each day.
  Quote getQuoteOfTheDay() {
    if (_allQuotes.isEmpty) {
      return const Quote(
        id: 0,
        quote: 'No quotes available.',
        author: 'System',
        category: 'general',
      );
    }

    final now = DateTime.now();
    // Create a deterministic index from the date
    final dateHash = now.year * 10000 + now.month * 100 + now.day;
    final index = dateHash % _allQuotes.length;
    return _allQuotes[index];
  }

  /// Returns quotes filtered by [category].
  List<Quote> getQuotesByCategory(String category) {
    return _allQuotes
        .where((q) => q.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  /// Searches quotes by [query] matching against quote text or author name.
  List<Quote> searchQuotes(String query) {
    if (query.trim().isEmpty) return [];

    final lowerQuery = query.toLowerCase();
    return _allQuotes.where((q) {
      return q.quote.toLowerCase().contains(lowerQuery) ||
          q.author.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Returns the count of quotes in a given [category].
  int getQuoteCount(String category) {
    return _allQuotes
        .where((q) => q.category.toLowerCase() == category.toLowerCase())
        .length;
  }
}
