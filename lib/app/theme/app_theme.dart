import 'package:flutter/material.dart';

/// Tokens taken from the HearMe prototype (Google AI Studio).
/// Change colors here only.
abstract class AppColors {
  static const Color primary = Color(0xFF315FC7);
  static const Color primaryLight = Color(0xFF5B87FF);
  static const Color violet = Color(0xFF6B66FF);
  static const Color background = Color(0xFFFAF9F6);
  static const Color text = Color(0xFF1A1D24);
  // Darkened from #64748B so small grey text on tinted chips still meets 4.5:1 contrast.
  static const Color textMuted = Color(0xFF5B6A80);
  static const Color hint = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE9ECF2);

  static const Color sos = Color(0xFFC93C2D);
  static const Color sosText = Color(0xFFB42318);
  static const Color sosSurface = Color(0xFFFFE4E2);

  static const Color helpSurface = Color(0xFFDCE9FF);
  static const Color helpTitle = Color(0xFF16284C);
  static const Color helpBody = Color(0xFF274073);

  static const Color complaintSurface = Color(0xFFFFE699);
  static const Color complaintTitle = Color(0xFF3D2B00);
  static const Color complaintBody = Color(0xFF5E450A);
  static const Color complaintArrow = Color(0xFF8B5E00);

  static const Color staffSurface = Color(0xFFEAE2FF);
  static const Color staffTitle = Color(0xFF281A59);
  static const Color staffArrow = Color(0xFF5B3CC4);

  static const LinearGradient button = LinearGradient(
    colors: <Color>[Color(0xFF315FC7), Color(0xFF4C78EA), Color(0xFF6B66FF)],
  );
}

abstract class AppTheme {
  static ThemeData get light {
    final ThemeData base = ThemeData(
      useMaterial3: true,
      fontFamily: 'NotoSans',
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary, primary: AppColors.primary),
      scaffoldBackgroundColor: AppColors.background,
    );
    // Noto Sans is bundled in assets/fonts (variable font, all Mongolian Cyrillic letters).
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.text),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50))),
    );
  }
}
