import 'package:flutter/material.dart';

ThemeData buildTheme(bool dark) {
  final seed = const Color(0xFF1B5E4A);
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: dark ? Brightness.dark : Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF121212) : const Color(0xFFF3F4F6),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: dark ? const Color(0xFF1A1A1A) : scheme.surface,
    ),
  );
}

Color heatColor(HeatUi kind, bool dark) {
  switch (kind) {
    case HeatUi.killer:
      return dark ? const Color(0xFF8B1E1E) : const Color(0xFFE57373);
    case HeatUi.safe:
      return dark ? const Color(0xFF1B5E20) : const Color(0xFF81C784);
    case HeatUi.modifier:
      return dark ? const Color(0xFF1565C0) : const Color(0xFF64B5F6);
    case HeatUi.action:
      return dark ? const Color(0xFFE65100) : const Color(0xFFFFB74D);
    case HeatUi.gone:
      return dark ? const Color(0xFF424242) : const Color(0xFFBDBDBD);
  }
}

enum HeatUi { killer, safe, modifier, action, gone }
