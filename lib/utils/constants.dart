import 'package:flutter/material.dart';

/// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Family Rewards';
  static const String appVersion = '1.0.0';

  // PIN Configuration
  static const int pinLength = 4;

  // Points Configuration
  static const int minPoints = 0;
  static const int maxPoints = 999999;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
}

/// App color scheme
class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);

  // Secondary Colors
  static const Color secondary = Color(0xFFFBBF24); // Amber
  static const Color secondaryDark = Color(0xFFF59E0B);
  static const Color secondaryLight = Color(0xFFFCD34D);

  // Accent Colors
  static const Color accent = Color(0xFFEC4899); // Pink
  static const Color success = Color(0xFF10B981); // Green
  static const Color warning = Color(0xFFF59E0B); // Orange
  static const Color error = Color(0xFFEF4444); // Red

  // Neutral Colors
  static const Color background = Color(0xFFF9FAFB);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color divider = Color(0xFFE5E7EB);

  // Child-Friendly Colors (for child UI)
  static const List<Color> kidFriendly = [
    Color(0xFFFBBF24), // Yellow
    Color(0xFF60A5FA), // Blue
    Color(0xFFEC4899), // Pink
    Color(0xFF10B981), // Green
    Color(0xFFF97316), // Orange
    Color(0xFF8B5CF6), // Purple
  ];
}
