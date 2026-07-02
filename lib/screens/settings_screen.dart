import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/history_provider.dart';
import '../utils/constants.dart';

/// Settings screen for managing preferences and displaying app details.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF9D4EDD)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.format_quote_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      children: [
        const SizedBox(height: 12),
        Text(
          AppConstants.appDescription,
          style: GoogleFonts.inter(fontSize: 14),
        ),
        const SizedBox(height: 8),
        Text(
          'Developed by: ${AppConstants.developerName}\nGitHub: ${AppConstants.developerGitHub}',
          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: SingleChildScrollView(
          child: Text(
            'At QuoteVerse, we respect your privacy. This application runs entirely locally on your device.\n\n'
            '• We do not collect, share, or store any personal data.\n'
            '• No internet access is required to use this application.\n'
            '• All settings, favorites, and history are stored locally using Hive database.\n\n'
            'Thank you for using QuoteVerse!',
            style: GoogleFonts.inter(fontSize: 14, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                Text(
                  'Manage preferences & info',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: isDark ? Colors.white70 : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          // Theme Settings Card
          _buildSectionHeader('Appearance'),
          _buildSettingsCard([
            Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) {
                return ListTile(
                  leading: Icon(themeProvider.themeIcon, color: const Color(0xFF6C63FF)),
                  title: const Text('App Theme'),
                  subtitle: Text(themeProvider.themeDisplayName),
                  trailing: DropdownButton<ThemeMode>(
                    value: themeProvider.themeMode,
                    underline: const SizedBox.shrink(),
                    onChanged: (mode) {
                      if (mode != null) themeProvider.setThemeMode(mode);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('System'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Light'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Dark'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ]),

          const SizedBox(height: 20),

          // Data Management Card
          _buildSectionHeader('Data Management'),
          _buildSettingsCard([
            ListTile(
              leading: const Icon(Icons.favorite_border_rounded, color: Color(0xFFFF6B6B)),
              title: const Text('Clear Favorites'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear Favorites'),
                    content: const Text('Are you sure you want to remove all saved quotes?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<FavoritesProvider>().clearAll();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Favorites cleared')),
                          );
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.history_rounded, color: Color(0xFF00B4D8)),
              title: const Text('Clear History'),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Clear History'),
                    content: const Text('Are you sure you want to clear recently viewed quotes?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          context.read<HistoryProvider>().clearAll();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('History cleared')),
                          );
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ]),

          const SizedBox(height: 20),

          // Info Card
          _buildSectionHeader('About'),
          _buildSettingsCard([
            ListTile(
              leading: const Icon(Icons.info_outline_rounded, color: Color(0xFF9D4EDD)),
              title: const Text('About QuoteVerse'),
              onTap: () => _showAboutDialog(context),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.star_outline_rounded, color: Color(0xFFFFD93D)),
              title: const Text('Rate App'),
              subtitle: const Text('Placeholder'),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Thank you for your rating! (Placeholder)'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined, color: Colors.grey),
              title: const Text('Privacy Policy'),
              onTap: () => _showPrivacyPolicy(context),
            ),
          ]),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}
