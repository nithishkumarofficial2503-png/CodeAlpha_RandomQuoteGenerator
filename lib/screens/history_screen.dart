import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quote_provider.dart';
import '../providers/history_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/quote_card.dart';

/// Screen showing the history of viewed quotes.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quoteProvider = Provider.of<QuoteProvider>(context);
    final historyProvider = Provider.of<HistoryProvider>(context);
    final historyQuotes = historyProvider.getHistoryQuotes(quoteProvider.allQuotes);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently Viewed'),
        actions: [
          if (historyQuotes.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear History'),
                    content: const Text('Are you sure you want to clear your reading history?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          historyProvider.clearAll();
                          Navigator.pop(context);
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
              },
              tooltip: 'Clear History',
            ),
        ],
      ),
      body: historyQuotes.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.history_rounded,
              title: 'No history yet',
              subtitle: 'Quotes you view on the home screen or categories will appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24, top: 8),
              itemCount: historyQuotes.length,
              itemBuilder: (context, index) {
                final quote = historyQuotes[index];
                return QuoteListTile(
                  quote: quote,
                  onTap: () {
                    quoteProvider.setCurrentQuote(quote);
                    Navigator.pop(context); // Go back to Home
                  },
                );
              },
            ),
    );
  }
}
