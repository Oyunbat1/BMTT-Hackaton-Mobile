import 'package:flutter/material.dart';

/// Placeholder theme until the teammate's UI (Google AI Studio export) arrives.
/// Change colors here only; views read them from Theme / AppColors.
abstract class AppColors {
  static const Color primary = Color(0xFF3949AB);
  static const Color sos = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
}

abstract class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
      );
}
