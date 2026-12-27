import 'package:flutter/material.dart';

/// Exact brand color palette for سُنَّة الأراك (Sunnah Al-Arak).
abstract final class AppColors {
  /// Warm cream primary background
  static const Color background = Color(0xFFFAF7F0);

  /// Pure white cards and containers
  static const Color surface = Color(0xFFFFFFFF);

  /// Thin gold border for cards and dividers
  static const Color goldBorder = Color(0xFFE5D9B6);

  /// Dark emerald green primary brand color
  static const Color primary = Color(0xFF114B32);
  static const Color primaryDark = Color(0xFF0A3221);
  static const Color primarySoft = Color(0xFFE6EFEA);

  /// Warm gold secondary accent color
  static const Color accent = Color(0xFFC59B27);
  static const Color accentSoft = Color(0xFFF8F2E1);

  /// Semantic alert / discount / error red
  static const Color error = Color(0xFFC0392B);
  static const Color errorSoft = Color(0xFFFAEAE8);

  /// Semantic confirmation / success green
  static const Color success = Color(0xFF27AE60);
  static const Color successSoft = Color(0xFFE8F6EE);

  /// Neutral typography colors
  static const Color textPrimary = Color(0xFF1E2421);
  static const Color textSecondary = Color(0xFF5D6862);
  static const Color textMuted = Color(0xFF8E9993);

  static const Color divider = Color(0xFFEDE5CF);
  static const Color shadow = Color(0x14114B32);
  static const Color warning = Color(0xFFD68910);
  static const Color warningSoft = Color(0xFFFEF5E7);
}
