import 'package:flutter/material.dart';

class AppTheme {
  // Brand Colors
  static const Color background = Color(0xFFF7F9FB);
  static const Color primaryContainer = Color(0xFF171B26); // Deep Navy
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFEBF14); // Gold Accent
  static const Color onSecondaryContainer = Color(0xFF6D4F00);
  
  // Surface Hierarchy
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF2F4F6);
  static const Color surfaceHigh = Color(0xFFE6E8EA);
  
  // Typography Colors
  static const Color onBackground = Color(0xFF191C1E);
  static const Color outlineVariant = Color(0xFFC6C6CC);

  // Typography Scales roughly based on Manrope/Inter guidelines
  static const TextStyle displayMd = TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: onBackground);
  static const TextStyle headlineSm = TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: onBackground);
  static const TextStyle titleMd = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: onBackground);
  static const TextStyle bodyMd = TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: onBackground);
  static const TextStyle labelMd = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: outlineVariant);

  // Elevation & Depth Strategy ("No-Line Rule")
  static final List<BoxShadow> ambientShadow = [
    BoxShadow(
      color: const Color(0x0F0B0F19), // Ambient depth
      blurRadius: 32,
      offset: const Offset(0, 12),
    )
  ];
}
