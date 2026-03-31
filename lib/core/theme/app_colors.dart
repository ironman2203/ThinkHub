import 'package:flutter/material.dart';

/// ThinkHub Color System
/// Primary: Deep Blue/Indigo (trust, focus)
/// Accent: Green (progress)
/// Warning: Amber (not red)
class AppColors {
  // Primary Colors
  static const primary = Color(0xFF3949AB); // Deep Indigo
  static const primaryLight = Color(0xFF6F79D4);
  static const primaryDark = Color(0xFF1A237E);
  
  // Accent Colors
  static const accent = Color(0xFF4CAF50); // Green for progress
  static const accentLight = Color(0xFF81C784);
  static const accentDark = Color(0xFF388E3C);
  
  // Warning & Status
  static const warning = Color(0xFFFFA726); // Amber, not red
  static const error = Color(0xFFEF5350);
  static const success = Color(0xFF66BB6A);
  static const info = Color(0xFF42A5F5);
  
  // Neutral Colors
  static const background = Color(0xFFF5F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF0F2F5);
  
  // Text Colors
  static const textPrimary = Color(0xFF1A1A1A);
  static const textSecondary = Color(0xFF757575);
  static const textTertiary = Color(0xFF9E9E9E);
  static const textDisabled = Color(0xFFBDBDBD);
  
  // Border & Divider
  static const border = Color(0xFFE0E0E0);
  static const divider = Color(0xFFEEEEEE);
  
  // Activity Status Colors
  static const statusActive = Color(0xFF4CAF50);
  static const statusInactive = Color(0xFFFFA726);
  static const statusCritical = Color(0xFFEF5350);
  
  // AI Colors
  static const aiPrimary = Color(0xFF7E57C2); // Purple for AI
  static const aiBackground = Color(0xFFF3E5F5);
  
  // Progress Colors
  static const progressLow = Color(0xFFEF5350);
  static const progressMedium = Color(0xFFFFA726);
  static const progressHigh = Color(0xFF66BB6A);
}
