import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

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
  // Placeholder and minor text: 4.5:1 or better on every light surface (WCAG 1.4.3).
  static const Color hint = Color(0xFF5B6A80);
  static const Color border = Color(0xFFE9ECF2);

  /// Form fields (WCAG 2.2): placeholder and icon 4.76:1 on white (1.4.3), outline 3.1:1 (1.4.11).
  static const Color fieldHint = Color(0xFF64748B);
  static const Color fieldBorder = Color(0xFF848FA1);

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
    // Every stop keeps white label text at 4.5:1 or more (WCAG 1.4.3).
    colors: <Color>[Color(0xFF315FC7), Color(0xFF4468DB), Color(0xFF5F5AF5)],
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

/// "Бараан горим" (dark mode), kept on this phone.
// ponytail: one colour filter over the finished screen instead of a second palette, because colours are
// written into some fifty files. It flips lightness, keeps the hue and lifts black to navy. Photos go
// through [DarkMode.photo], which undoes it. Ceiling: shadows turn into faint glows, the keyboard stays
// light, and a photo's darkest shadows stop at navy. Upgrade: a real dark ThemeData once AppColors is a
// ThemeExtension.
abstract class DarkMode {
  static final GetStorage _box = GetStorage();
  static final RxBool on = (_box.read<bool>('darkMode') ?? false).obs;

  static void toggle() {
    on.toggle();
    _box.write('darkMode', on.value);
  }

  /// What black becomes (red, green, blue, each 0 to 1): the navy of the prototype's dark screens.
  static const List<double> _navy = <double>[0.055, 0.086, 0.157];

  // Per channel: out = navy + (1 - navy) * (c + 1 - 2/3 * (r + g + b)). A half turn of hue around grey
  // after an inversion, so white becomes black and blue stays blue.
  static final ColorFilter _dark = ColorFilter.matrix(<double>[
    for (int i = 0; i < 3; i++) ...<double>[
      for (int j = 0; j < 3; j++) (1 - _navy[i]) * ((i == j ? 1 : 0) - 2 / 3),
      0,
      255,
    ],
    0,
    0,
    0,
    1,
    0,
  ]);

  // The inverse of [_dark]: out = x + 1 - 2/3 * sum(x), where x = (c - navy) / (1 - navy).
  static final ColorFilter _undo = ColorFilter.matrix(<double>[
    for (int i = 0; i < 3; i++) ...<double>[
      for (int j = 0; j < 3; j++) ((i == j ? 1 : 0) - 2 / 3) / (1 - _navy[j]),
      0,
      255 *
          (1 -
              _navy[i] / (1 - _navy[i]) +
              2 / 3 * (_navy[0] / (1 - _navy[0]) + _navy[1] / (1 - _navy[1]) + _navy[2] / (1 - _navy[2]))),
    ],
    0,
    0,
    0,
    1,
    0,
  ]);

  /// Wraps the whole app (see `main.dart`).
  static Widget app(Widget child) => Obx(
    () => on.value
        ? AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: ColorFiltered(colorFilter: _dark, child: child),
          )
        : child,
  );

  /// Wraps a photo, so it keeps its own colours in dark mode.
  static Widget photo(Widget child) => Obx(() => on.value ? ColorFiltered(colorFilter: _undo, child: child) : child);
}
