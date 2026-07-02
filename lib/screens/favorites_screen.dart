import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/quote_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/quote_card.dart';

/// Screen displaying the user's favorite quotes.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quoteProvider = Provider.of<QuoteProvider>(context);
    final favProvider = Provider.of<FavoritesProvider>(context);
    final favoriteQuotes = favProvider.getFavoriteQuotes(quoteProvider.allQuotes);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              'Favorites',
              style: Theme.of(context).textTheme.displayMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Your collection of saved quotes',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: isDark ? Colors.white70 : Colors.grey.shade600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: favoriteQuotes.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.favorite_border_rounded,
                    title: 'No favorite quotes yet.',
                    subtitle: 'Quotes you mark as favorite will appear here.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: favoriteQuotes.length,
                    itemBuilder: (context, index) {
                      final quote = favoriteQuotes[index];
                      return Dismissible(
                        key: ValueKey(quote.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          color: const Color(0xFFFF6B6B),
                          child: const Icon(
                            Icons.delete_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        onDismissed: (_) {
                          favProvider.removeFavorite(quote.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Removed from favorites'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: QuoteListTile(
                          quote: quote,
                          onTap: () {
                            quoteProvider.setCurrentQuote(quote);
                          },
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.favorite_rounded,
                              color: Color(0xFFFF6B6B),
                            ),
                            onPressed: () => favProvider.removeFavorite(quote.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
