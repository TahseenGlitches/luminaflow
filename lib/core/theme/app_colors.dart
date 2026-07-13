import 'package:flutter/material.dart';

/// LuminaFlow Premium Color System
/// Dark mode first, with elegant light mode support
class AppColors {
  AppColors._();

  // ─── Core Palette ─────────────────────────────────────────────
  static const Color midnightNavy = Color(0xFF0A0E1A);
  static const Color deepNavy = Color(0xFF0D1221);
  static const Color richNavy = Color(0xFF141928);
  static const Color surfaceNavy = Color(0xFF1A2035);
  static const Color cardNavy = Color(0xFF1E2640);
  static const Color elevatedNavy = Color(0xFF242C47);

  static const Color warmSand = Color(0xFFF5EDD6);
  static const Color softSand = Color(0xFFFAF5EC);
  static const Color lightSand = Color(0xFFFFFBF4);
  static const Color darkSand = Color(0xFFE8D5B0);

  static const Color auroraTeal = Color(0xFF4ECDC4);
  static const Color deepTeal = Color(0xFF38B2A8);
  static const Color lightTeal = Color(0xFF7EDDD7);
  static const Color softTeal = Color(0xFFB2EDE9);

  static const Color sageMist = Color(0xFF89B4A0);
  static const Color deepSage = Color(0xFF6A9A85);
  static const Color lightSage = Color(0xFFAAD4C0);

  static const Color roseAccent = Color(0xFFFF6B9D);
  static const Color softRose = Color(0xFFFFB3CE);
  static const Color deepRose = Color(0xFFE84C84);

  static const Color goldenAmber = Color(0xFFC9A96E);
  static const Color softAmber = Color(0xFFE8C990);
  static const Color deepAmber = Color(0xFFB08A50);

  static const Color lavender = Color(0xFFA78BFA);
  static const Color softLavender = Color(0xFFD4BBFD);

  static const Color skyBlue = Color(0xFF60A5FA);
  static const Color softSky = Color(0xFF93C5FD);

  // ─── Priority Colors ─────────────────────────────────────────
  static const Color priorityHigh = Color(0xFFFF6B6B);
  static const Color priorityMedium = Color(0xFFFFD93D);
  static const Color priorityLow = Color(0xFF6BDEA0);

  // ─── Semantic Colors ──────────────────────────────────────────
  static const Color success = Color(0xFF6BDEA0);
  static const Color warning = Color(0xFFFFD93D);
  static const Color error = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF60A5FA);

  // ─── Dark Theme ───────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0A0E1A);
  static const Color darkSurface = Color(0xFF141928);
  static const Color darkCard = Color(0xFF1E2640);
  static const Color darkBorder = Color(0xFF2A3655);
  static const Color darkDivider = Color(0xFF1F2C44);

  static const Color darkTextPrimary = Color(0xFFE8EAED);
  static const Color darkTextSecondary = Color(0xFF9AA5B4);
  static const Color darkTextTertiary = Color(0xFF5C6B82);
  static const Color darkTextDisabled = Color(0xFF3D4B63);

  // ─── Light Theme ──────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF8F4EE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFBF5);
  static const Color lightBorder = Color(0xFFE8DCC8);
  static const Color lightDivider = Color(0xFFEFE5D0);

  static const Color lightTextPrimary = Color(0xFF1A1F2E);
  static const Color lightTextSecondary = Color(0xFF4A5568);
  static const Color lightTextTertiary = Color(0xFF718096);
  static const Color lightTextDisabled = Color(0xFFA0AEC0);

  // ─── Time-of-Day Gradients ────────────────────────────────────
  static const List<Color> dawnGradient = [
    Color(0xFF1A1040),
    Color(0xFF2D1B69),
    Color(0xFF7B2D8B),
    Color(0xFFFF6B6B),
    Color(0xFFFFB347),
  ];

  static const List<Color> dayGradient = [
    Color(0xFF0D1B2A),
    Color(0xFF1B3A5C),
    Color(0xFF2E6D9E),
    Color(0xFF4ECDC4),
  ];

  static const List<Color> duskGradient = [
    Color(0xFF1A0A2E),
    Color(0xFF4A1942),
    Color(0xFF8B3A62),
    Color(0xFFE8855C),
    Color(0xFFFFCC70),
  ];

  static const List<Color> nightGradient = [
    Color(0xFF0A0E1A),
    Color(0xFF0D1530),
    Color(0xFF101E3F),
    Color(0xFF142A50),
  ];

  // ─── Feature Gradients ────────────────────────────────────────
  static const List<Color> taskGradient = [
    Color(0xFF4ECDC4),
    Color(0xFF38B2A8),
  ];

  static const List<Color> focusGradient = [
    Color(0xFFA78BFA),
    Color(0xFF7C3AED),
  ];

  static const List<Color> habitGradient = [
    Color(0xFF6BDEA0),
    Color(0xFF38A169),
  ];

  static const List<Color> noteGradient = [
    Color(0xFFC9A96E),
    Color(0xFFB08A50),
  ];

  static const List<Color> insightGradient = [
    Color(0xFF60A5FA),
    Color(0xFF3B82F6),
  ];

  // ─── Glassmorphism ───────────────────────────────────────────
  static Color glassLight = Colors.white.withOpacity(0.08);
  static Color glassBorder = Colors.white.withOpacity(0.12);
  static Color glassDark = Colors.black.withOpacity(0.2);

  // ─── Habit Colors ─────────────────────────────────────────────
  static const List<Color> habitColors = [
    Color(0xFF4ECDC4),
    Color(0xFF6BDEA0),
    Color(0xFFFF6B9D),
    Color(0xFFC9A96E),
    Color(0xFFA78BFA),
    Color(0xFF60A5FA),
    Color(0xFFFF6B6B),
    Color(0xFFFFD93D),
  ];
}
