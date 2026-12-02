import 'package:flutter/material.dart';

import 'lunara_colors.dart';

/// Bundled Roboto body styles and a platform serif display family.
class LunaraTypography {
  LunaraTypography._();

  static TextStyle displayLarge({
    Color color = LunaraColors.textPrimary,
    double fontSize = 36,
    FontWeight fontWeight = FontWeight.w500,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['Noto Serif', 'serif', 'Roboto'],
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.15,
      letterSpacing: letterSpacing ?? 0.5,
    );
  }

  static TextStyle displayMedium({
    Color color = LunaraColors.textPrimary,
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['Noto Serif', 'serif', 'Roboto'],
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.2,
      letterSpacing: letterSpacing ?? 0.2,
    );
  }

  static TextStyle displaySmall({
    Color color = LunaraColors.textPrimary,
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w600,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['Noto Serif', 'serif', 'Roboto'],
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.25,
    );
  }

  static TextStyle serifItalic({
    Color color = LunaraColors.accentGold,
    double fontSize = 14,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['Noto Serif', 'serif', 'Roboto'],
      color: color,
      fontSize: fontSize,
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w500,
      height: 1.4,
    );
  }

  static TextStyle title({
    Color color = LunaraColors.textPrimary,
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 1.35,
    );
  }

  static TextStyle body({
    Color color = LunaraColors.textSecondary,
    double fontSize = 14.5,
    FontWeight fontWeight = FontWeight.w400,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.55,
    );
  }

  static TextStyle label({
    Color color = LunaraColors.textPrimary,
    double fontSize = 13.5,
    FontWeight fontWeight = FontWeight.w500,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: 1.3,
    );
  }

  static TextStyle caption({
    Color color = LunaraColors.textTertiary,
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w400,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: 1.35,
    );
  }
}
