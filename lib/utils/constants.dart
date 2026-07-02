import 'package:flutter/material.dart';

/// App-wide constants for the QuoteVerse application.
class AppConstants {
  AppConstants._(); // Prevent instantiation

  // ── App Info ──
  static const String appName = 'QuoteVerse';
  static const String appVersion = '1.0.0';
  static const String appDescription =
      'A beautiful random quote generator with 120+ inspirational quotes.';
  static const String developerName = 'Nithish';
  static const String developerGitHub = 'github.com/nithish';

  // ── Animation Durations ──
  static const Duration quickAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 400);
  static const Duration slowAnimation = Duration(milliseconds: 600);
  static const Duration splashDuration = Duration(milliseconds: 2500);

  // ── Category Definitions ──
  static const List<CategoryInfo> categories = [
    CategoryInfo(
      name: 'motivation',
      displayName: 'Motivation',
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF6B6B),
      gradient: [Color(0xFFFF6B6B), Color(0xFFEE5A24)],
    ),
    CategoryInfo(
      name: 'success',
      displayName: 'Success',
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFFFD93D),
      gradient: [Color(0xFFFFD93D), Color(0xFFF9A825)],
    ),
    CategoryInfo(
      name: 'life',
      displayName: 'Life',
      icon: Icons.favorite_rounded,
      color: Color(0xFF6C63FF),
      gradient: [Color(0xFF6C63FF), Color(0xFF5A52D5)],
    ),
    CategoryInfo(
      name: 'happiness',
      displayName: 'Happiness',
      icon: Icons.sentiment_very_satisfied_rounded,
      color: Color(0xFF2ECC71),
      gradient: [Color(0xFF2ECC71), Color(0xFF27AE60)],
    ),
    CategoryInfo(
      name: 'learning',
      displayName: 'Learning',
      icon: Icons.auto_stories_rounded,
      color: Color(0xFF00B4D8),
      gradient: [Color(0xFF00B4D8), Color(0xFF0077B6)],
    ),
    CategoryInfo(
      name: 'programming',
      displayName: 'Programming',
      icon: Icons.code_rounded,
      color: Color(0xFF9D4EDD),
      gradient: [Color(0xFF9D4EDD), Color(0xFF7B2CBF)],
    ),
    CategoryInfo(
      name: 'leadership',
      displayName: 'Leadership',
      icon: Icons.groups_rounded,
      color: Color(0xFFE76F51),
      gradient: [Color(0xFFE76F51), Color(0xFFD35400)],
    ),
    CategoryInfo(
      name: 'wisdom',
      displayName: 'Wisdom',
      icon: Icons.psychology_rounded,
      color: Color(0xFF219EBC),
      gradient: [Color(0xFF219EBC), Color(0xFF126782)],
    ),
  ];

  /// Returns the [CategoryInfo] for a given category name.
  static CategoryInfo getCategoryInfo(String name) {
    return categories.firstWhere(
      (c) => c.name.toLowerCase() == name.toLowerCase(),
      orElse: () => const CategoryInfo(
        name: 'general',
        displayName: 'General',
        icon: Icons.format_quote_rounded,
        color: Color(0xFF6C63FF),
        gradient: [Color(0xFF6C63FF), Color(0xFF5A52D5)],
      ),
    );
  }
}

/// Immutable data class holding display info for a quote category.
class CategoryInfo {
  final String name;
  final String displayName;
  final IconData icon;
  final Color color;
  final List<Color> gradient;

  const CategoryInfo({
    required this.name,
    required this.displayName,
    required this.icon,
    required this.color,
    required this.gradient,
  });
}
