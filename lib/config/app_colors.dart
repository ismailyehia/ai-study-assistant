import 'package:flutter/material.dart';

/// App color palette — matching the StudyAI design system
/// Light purple theme with clean white backgrounds
class AppColors {
  AppColors._();

  // ── Primary Brand Colors ──
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFF8B7FFF);
  static const Color primaryDark = Color(0xFF5A4BD1);
  static const Color primarySoft = Color(0xFFEDE9FF);
  static const Color primaryBg = Color(0xFFF5F3FF);

  // ── Secondary Colors ──
  static const Color secondary = Color(0xFF00D2FF);
  static const Color secondaryLight = Color(0xFF5CE1FF);
  static const Color secondaryDark = Color(0xFF00A3CC);

  // ── Accent Colors ──
  static const Color accent = Color(0xFFFF6584);
  static const Color accentLight = Color(0xFFFF8FA5);
  static const Color accentDark = Color(0xFFE04060);

  // ── Semantic Colors ──
  static const Color success = Color(0xFF00C853);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFFFB300);
  static const Color warningLight = Color(0xFFFFF8E1);
  static const Color error = Color(0xFFFF5252);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color info = Color(0xFF448AFF);
  static const Color infoLight = Color(0xFFE3F2FD);

  // ── Dark Mode Colors ──
  static const Color darkBg = Color(0xFF0F0E17);
  static const Color darkSurface = Color(0xFF1A1A2E);
  static const Color darkCard = Color(0xFF16213E);
  static const Color darkCardAlt = Color(0xFF1E2D4A);
  static const Color darkBorder = Color(0xFF2A2A4A);
  static const Color darkTextPrimary = Color(0xFFF5F5F5);
  static const Color darkTextSecondary = Color(0xFFB0B0C8);
  static const Color darkTextHint = Color(0xFF6E6E8A);

  // ── Light Mode Colors (matching the design) ──
  static const Color lightBg = Color(0xFFFAF9FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardAlt = Color(0xFFF3F0FF);
  static const Color lightBorder = Color(0xFFEAE6F7);
  static const Color lightTextPrimary = Color(0xFF000000); // Solid black for readability
  static const Color lightTextSecondary = Color(0xFF333333); // Very dark gray
  static const Color lightTextHint = Color(0xFF555555); // Darker hint for visibility

  // ── Gradient Definitions ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF8B5CF6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient purpleCardGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [darkBg, Color(0xFF1A1A3E), primary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF00D2FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFFFF6584), Color(0xFFFFB300)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient coolGradient = LinearGradient(
    colors: [Color(0xFF00D2FF), Color(0xFF6C5CE7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF00C853), Color(0xFF00E676)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Feature Card Colors ──
  static const Color summarizeColor = Color(0xFF6C5CE7);
  static const Color quizColor = Color(0xFFFF6584);
  static const Color chatColor = Color(0xFF00D2FF);
  static const Color explainColor = Color(0xFFFFB300);

  // ── Category Colors for Statistics ──
  static const List<Color> chartColors = [
    Color(0xFF6C5CE7),
    Color(0xFF00D2FF),
    Color(0xFFFF6584),
    Color(0xFFFFB300),
    Color(0xFF00C853),
    Color(0xFF9D4EDD),
  ];
}
