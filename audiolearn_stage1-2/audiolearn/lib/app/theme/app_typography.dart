import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextTheme textTheme(TextTheme base) => GoogleFonts.plusJakartaSansTextTheme(base)
      .apply(bodyColor: AppColors.textPrimary, displayColor: AppColors.textPrimary);

  /// Sans-serif principale (Plus Jakarta Sans).
  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.textPrimary,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  /// Serif littéraire pour les titres de livres.
  static TextStyle serifTitle({
    double size = 22,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.textPrimary,
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.18,
      );

  static TextStyle pageTitle() => sans(size: 24, weight: FontWeight.w800);
  static TextStyle sectionTitle() => sans(size: 19, weight: FontWeight.w700);
  static TextStyle body() => sans(size: 14, color: AppColors.textSecondary);
  static TextStyle label() => sans(size: 12, weight: FontWeight.w600, color: AppColors.textSecondary);
  static TextStyle overline() =>
      sans(size: 11, weight: FontWeight.w800, color: AppColors.lavender, letterSpacing: 1.1);
}
