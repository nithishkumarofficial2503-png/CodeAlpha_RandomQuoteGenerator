import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/quote_model.dart';
import '../providers/quote_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/history_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/constants.dart';
import '../widgets/animated_gradient_background.dart';
import 'categories_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';
import 'history_screen.dart';

/// The main home screen of QuoteVerse.
///
/// Displays the quote of the day, current random quote with action buttons,
/// and bottom navigation for accessing other screens.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _quoteAnimController;
  late Animation<double> _quoteAnimation;

  // Key to trigger rebuild of the quote display with animation
  Key _quoteKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _quoteAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _quoteAnimation = CurvedAnimation(
      parent: _quoteAnimController,
      curve: Curves.easeOutCubic,
    );
    _quoteAnimController.forward();

    // Track initial quote in history
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final quote = context.read<QuoteProvider>().currentQuote;
      if (quote != null) {
        context.read<HistoryProvider>().addToHistory(quote.id);
      }
    });
  }

  @override
  void dispose() {
    _quoteAnimController.dispose();
    super.dispose();
  }

  void _onNewQuote() {
    // Animate out, change quote, animate in
    _quoteAnimController.reverse().then((_) {
      context.read<QuoteProvider>().getNewQuote();
      final quote = context.read<QuoteProvider>().currentQuote;
      if (quote != null) {
        context.read<HistoryProvider>().addToHistory(quote.id);
      }
      setState(() {
        _quoteKey = UniqueKey();
      });
      _quoteAnimController.forward();
    });
  }

  void _onShareQuote(Quote quote) {
    Share.share(quote.shareText);
  }

  void _onCopyQuote(Quote quote) {
    Clipboard.setData(ClipboardData(text: quote.shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              'Quote copied!',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF6C63FF),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _onToggleFavorite(Quote quote) async {
    final favProvider = context.read<FavoritesProvider>();
    final wasAdded = await favProvider.toggleFavorite(quote.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              wasAdded ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              wasAdded ? 'Added to favorites!' : 'Removed from favorites',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
          ],
        ),
        backgroundColor: wasAdded ? const Color(0xFFFF6B6B) : Colors.grey.shade700,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildHomeBody(),
      const CategoriesScreen(),
      const SearchScreen(),
      const FavoritesScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedGradientBackground(
        child: screens[_currentIndex],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeBody() {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.format_quote_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'QuoteVerse',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.history_rounded),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HistoryScreen(),
                    ),
                  );
                },
                tooltip: 'History',
              ),
              Consumer<ThemeProvider>(
                builder: (context, themeProvider, _) {
                  return IconButton(
                    icon: Icon(themeProvider.themeIcon),
                    onPressed: () => themeProvider.toggleTheme(),
                    tooltip: 'Theme: ${themeProvider.themeDisplayName}',
                  );
                },
              ),
            ],
          ),

          // Content
          SliverToBoxAdapter(
            child: Consumer<QuoteProvider>(
              builder: (context, quoteProvider, _) {
                if (quoteProvider.isLoading) {
                  return const SizedBox(
                    height: 400,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6C63FF),
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    const SizedBox(height: 8),

                    // Quote of the Day section
                    _buildQuoteOfTheDay(quoteProvider),

                    const SizedBox(height: 24),

                    // Main quote card
                    _buildMainQuoteCard(quoteProvider),

                    const SizedBox(height: 24),

                    // Action buttons
                    _buildActionButtons(quoteProvider),

                    const SizedBox(height: 32),

                    // New Quote button
                    _buildNewQuoteButton(),

                    const SizedBox(height: 40),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteOfTheDay(QuoteProvider quoteProvider) {
    final qotd = quoteProvider.quoteOfTheDay;
    if (qotd == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFFFFD93D).withValues(alpha: 0.15),
                    const Color(0xFFF9A825).withValues(alpha: 0.08),
                  ]
                : [
                    const Color(0xFFFFD93D).withValues(alpha: 0.2),
                    const Color(0xFFFFF3CD).withValues(alpha: 0.5),
                  ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFFFD93D).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFF9A825),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  'QUOTE OF THE DAY',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFF9A825),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              qotd.quote,
              style: GoogleFonts.playfairDisplay(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.85)
                    : const Color(0xFF2D3436),
                height: 1.5,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              '— ${qotd.author}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFF9A825),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, delay: 200.ms)
        .slideY(begin: -0.1, end: 0, duration: 500.ms);
  }

  Widget _buildMainQuoteCard(QuoteProvider quoteProvider) {
    final quote = quoteProvider.currentQuote;
    if (quote == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _quoteAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(_quoteAnimation),
        child: Container(
          key: _quoteKey,
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            gradient: isDark
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1E2746), Color(0xFF16213E)],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Color(0xFFF5F3FF)],
                  ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.9),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.3)
                    : const Color(0xFF6C63FF).withValues(alpha: 0.12),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
              if (!isDark)
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.9),
                  blurRadius: 15,
                  offset: const Offset(-3, -3),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                // Decorative quote marks
                Positioned(
                  top: -15,
                  left: 15,
                  child: Text(
                    '\u201C',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 120,
                      fontWeight: FontWeight.w900,
                      color: isDark
                          ? const Color(0xFF6C63FF).withValues(alpha: 0.1)
                          : const Color(0xFF6C63FF).withValues(alpha: 0.06),
                      height: 1,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40,
                  right: 15,
                  child: Text(
                    '\u201D',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 120,
                      fontWeight: FontWeight.w900,
                      color: isDark
                          ? const Color(0xFF6C63FF).withValues(alpha: 0.1)
                          : const Color(0xFF6C63FF).withValues(alpha: 0.06),
                      height: 1,
                    ),
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppConstants.getCategoryInfo(quote.category)
                              .color
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          quote.category.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppConstants.getCategoryInfo(quote.category).color,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Quote text
                      Text(
                        quote.quote,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.92)
                              : const Color(0xFF2D3436),
                          height: 1.6,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Gradient divider
                      Container(
                        width: 50,
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFFFF6B6B)],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Author
                      Text(
                        '— ${quote.author}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? const Color(0xFF9D4EDD)
                              : const Color(0xFF6C63FF),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(QuoteProvider quoteProvider) {
    final quote = quoteProvider.currentQuote;
    if (quote == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Consumer<FavoritesProvider>(
        builder: (context, favProvider, _) {
          final isFav = favProvider.isFavorite(quote.id);

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: isFav
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: 'Favorite',
                color: isFav ? const Color(0xFFFF6B6B) : null,
                isDark: isDark,
                onTap: () => _onToggleFavorite(quote),
              ),
              _ActionButton(
                icon: Icons.share_rounded,
                label: 'Share',
                isDark: isDark,
                onTap: () => _onShareQuote(quote),
              ),
              _ActionButton(
                icon: Icons.copy_rounded,
                label: 'Copy',
                isDark: isDark,
                onTap: () => _onCopyQuote(quote),
              ),
            ],
          );
        },
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: 300.ms)
        .slideY(begin: 0.2, end: 0, duration: 400.ms);
  }

  Widget _buildNewQuoteButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _onNewQuote,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6C63FF),
            foregroundColor: Colors.white,
            elevation: 6,
            shadowColor: const Color(0xFF6C63FF).withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_awesome_rounded, size: 22),
              const SizedBox(width: 10),
              Text(
                'New Quote',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: 400.ms)
        .slideY(begin: 0.2, end: 0, duration: 400.ms);
  }

  Widget _buildBottomNav() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF16213E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.grey.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.transparent,
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_rounded),
            activeIcon: Icon(Icons.category_rounded),
            label: 'Categories',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            activeIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border_rounded),
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_rounded),
            activeIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// A circular action button with icon and label.
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final bool isDark;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ?? (isDark ? Colors.white70 : Colors.grey.shade600);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : Colors.white,
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.2),
              ),
              boxShadow: [
                if (!isDark)
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Icon(icon, color: buttonColor, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.6)
                  : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
