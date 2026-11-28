import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';

class ZenTypography {
  static TextStyle displayHero(Color color) {
    return TextStyle(
      fontFamily: 'Newsreader',
      fontSize: 60,
      fontWeight: FontWeight.w500,
      color: color,
      letterSpacing: -1.2,
      height: 1.08,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle monoEyebrow(Color color) {
    return TextStyle(
      fontFamily: 'JetBrainsMono',
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
      color: color,
      letterSpacing: 0.92,
      height: 1.30,
    );
  }

  static TextStyle tabular(TextStyle base) {
    return base.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle serifItalic(TextStyle base) {
    return base.copyWith(
      fontFamily: 'Newsreader',
      fontStyle: FontStyle.italic,
    );
  }

  static TextTheme getTextTheme(Color primary, Color secondary, Color tertiary) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'Newsreader',
        fontSize: 44,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: -0.88,
        height: 1.12,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Newsreader',
        fontSize: 32,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: -0.48,
        height: 1.18,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Newsreader',
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: -0.24,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Newsreader',
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: -0.1,
        height: 1.28,
      ),
      titleMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: 0.0,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: primary,
        letterSpacing: 0.0,
        height: 1.60,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: secondary,
        letterSpacing: 0.0,
        height: 1.55,
      ),
      labelLarge: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: primary,
        letterSpacing: 0.15,
        height: 1.20,
      ),
      labelSmall: TextStyle(
        fontFamily: 'JetBrainsMono',
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        color: secondary,
        letterSpacing: 0.92,
        height: 1.30,
      ),
    );
  }
}
