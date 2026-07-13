import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// LuminaFlow Premium Typography System
/// Playfair Display for headings, Inter for body
class AppTypography {
  AppTypography._();

  // ─── Font Families ────────────────────────────────────────────
  static String get displayFamily => GoogleFonts.playfairDisplay().fontFamily!;
  static String get bodyFamily => GoogleFonts.inter().fontFamily!;

  // ─── Display Styles (Playfair Display) ───────────────────────
  static TextStyle displayLarge(Color color) => GoogleFonts.playfairDisplay(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.5,
        height: 1.2,
      );

  static TextStyle displayMedium(Color color) => GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.3,
        height: 1.25,
      );

  static TextStyle displaySmall(Color color) => GoogleFonts.playfairDisplay(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.2,
        height: 1.3,
      );

  // ─── Heading Styles (Inter) ───────────────────────────────────
  static TextStyle headlineLarge(Color color) => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.3,
        height: 1.3,
      );

  static TextStyle headlineMedium(Color color) => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.2,
        height: 1.35,
      );

  static TextStyle headlineSmall(Color color) => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.1,
        height: 1.4,
      );

  // ─── Title Styles ─────────────────────────────────────────────
  static TextStyle titleLarge(Color color) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: -0.1,
        height: 1.4,
      );

  static TextStyle titleMedium(Color color) => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: 0,
        height: 1.45,
      );

  static TextStyle titleSmall(Color color) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: 0.1,
        height: 1.45,
      );

  // ─── Body Styles ──────────────────────────────────────────────
  static TextStyle bodyLarge(Color color) => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.6,
      );

  static TextStyle bodyMedium(Color color) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.55,
      );

  static TextStyle bodySmall(Color color) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.5,
      );

  // ─── Label Styles ─────────────────────────────────────────────
  static TextStyle labelLarge(Color color) => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 0.1,
      );

  static TextStyle labelMedium(Color color) => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: 0.5,
      );

  static TextStyle labelSmall(Color color) => GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: color,
        letterSpacing: 0.8,
      );

  // ─── Special Styles ───────────────────────────────────────────
  static TextStyle quote(Color color) => GoogleFonts.playfairDisplay(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        color: color,
        height: 1.6,
      );

  static TextStyle number(Color color) => GoogleFonts.inter(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -1.0,
      );

  static TextStyle timerDisplay(Color color) => GoogleFonts.inter(
        fontSize: 72,
        fontWeight: FontWeight.w200,
        color: color,
        letterSpacing: -4.0,
      );

  static TextStyle tag(Color color) => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 0.8,
      );
}
