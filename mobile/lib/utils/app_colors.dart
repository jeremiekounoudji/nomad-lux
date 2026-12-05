import 'package:flutter/material.dart';

/// Instagram light palette. Never inline a hex color in a view: add it here.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFAFAFA); // inputs, chips
  static const Color fill = Color(0xFFEFEFEF); // secondary buttons, skeleton base
  static const Color shimmerHighlight = Color(0xFFF8F8F8);

  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF737373);
  static const Color textTertiary = Color(0xFF8E8E8E);
  static const Color textOnAccent = Color(0xFFFFFFFF);

  static const Color divider = Color(0xFFDBDBDB);
  static const Color border = Color(0xFFDBDBDB);

  static const Color accent = Color(0xFF0095F6); // links, primary buttons
  static const Color accentPressed = Color(0xFF1877F2);
  static const Color accentDisabled = Color(0xFFB2DFFC);
  static const Color like = Color(0xFFFF3040);
  static const Color error = Color(0xFFED4956);
  static const Color success = Color(0xFF58C322);
  static const Color warning = Color(0xFFF5A623);

  static const Color toast = Color(0xFF262626); // Instagram snackbar
  static const Color scrim = Color(0x66000000);
  static const Color mediaScrim = Color(0x99000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  /// Story ring gradient (yellow → orange → pink → purple).
  static const List<Color> storyGradient = [
    Color(0xFFFEDA75),
    Color(0xFFFA7E1E),
    Color(0xFFD62976),
    Color(0xFF962FBF),
    Color(0xFF4F5BD5),
  ];
  static const Color storySeen = Color(0xFFDBDBDB);

  static const List<Color> confetti = [
    Color(0xFFFEDA75),
    Color(0xFFFA7E1E),
    Color(0xFFD62976),
    Color(0xFF962FBF),
    Color(0xFF4F5BD5),
    Color(0xFF0095F6),
  ];
}
