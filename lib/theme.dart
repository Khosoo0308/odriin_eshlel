import 'package:flutter/material.dart';

const accent = Color(0xFFF2A541);
const navy = Color(0xFF03052E);
const navyCard = Color(0xFF0A0F5C);

ThemeData buildTheme(bool dark) {
  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: accent,
    onPrimary: navy,
    surface: dark ? navy : const Color(0xFFF6F5FB),
    onSurface: dark ? Colors.white : navy,
    surfaceContainerHighest: dark ? navyCard : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(backgroundColor: scheme.surface, foregroundColor: scheme.onSurface, elevation: 0),
  );
}
