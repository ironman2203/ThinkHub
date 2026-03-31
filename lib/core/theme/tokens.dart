import 'package:flutter/material.dart';

/// Design system tokens for ThinkHub
/// Follow these spacing/sizing rules throughout the app
class ThinkHubTokens {
  // SPACING (8px grid system)
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacing2Xl = 48.0;

  // COLORS - Semantic naming for clarity
  static const Color primary = Color(0xFF3949AB); // Deep Indigo
  static const Color primaryLight = Color(0xFF5C6BC0);
  static const Color primaryDark = Color(0xFF283593);

  static const Color success = Color(0xFF4CAF50); // Progress Green
  static const Color successLight = Color(0xFF81C784);

  static const Color warning = Color(0xFFFFA726); // Amber Alert
  static const Color warningLight = Color(0xFFFFB74D);

  static const Color error = Color(0xFFE57373); // Soft Red
  static const Color errorLight = Color(0xFFEF5350);

  static const Color aiPurple = Color(0xFF7E57C2); // AI Magic
  static const Color aiPurpleLight = Color(0xFF9575CD);

  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);

  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE0E0E0);

  // RADIUS - Consistent corner rounding
  static const double radiusXs = 8.0;
  static const double radiusSm = 12.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 24.0;
  static const double radiusXl = 32.0;

  // ELEVATION
  static const double elevationSm = 2.0;
  static const double elevationMd = 4.0;
  static const double elevationLg = 8.0;

  // ICON SIZES
  static const double iconSm = 20.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;
}
