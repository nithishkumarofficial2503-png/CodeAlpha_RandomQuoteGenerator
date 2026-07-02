/// Data model representing a single quote.
///
/// Each quote has a unique [id], the [quote] text, the [author] name,
/// and a [category] for filtering purposes.
class Quote {
  final int id;
  final String quote;
  final String author;
  final String category;

  const Quote({
    required this.id,
    required this.quote,
    required this.author,
    required this.category,
  });

  /// Creates a [Quote] from a JSON map.
  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'] as int,
      quote: json['quote'] as String,
      author: json['author'] as String,
      category: json['category'] as String,
    );
  }

  /// Converts this [Quote] to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'quote': quote,
      'author': author,
      'category': category,
    };
  }

  /// Returns a formatted string for sharing.
  String get shareText => '"$quote"\n\n— $author';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Quote && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Quote(id: $id, author: $author, category: $category)';
}
