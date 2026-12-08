// lib/p2/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'tokens.dart';

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'PlusJakartaSans',
    colorScheme: const ColorScheme.light(
      primary: Tk.primary,
      onPrimary: Colors.white,
      secondary: Tk.secondary,
      surface: Tk.surface,
      onSurface: Tk.text,
      surfaceTint: Colors.transparent,
    ),
    scaffoldBackgroundColor: Tk.surface,
  );
  OutlineInputBorder b(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Tk.rInput),
    borderSide: BorderSide(color: c, width: 1.5),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: Tk.text, displayColor: Tk.text),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Tk.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans', fontSize: 15, color: Tk.disabled),
      enabledBorder: b(Tk.border),
      focusedBorder: b(Tk.primary),
      border: b(Tk.border),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Tk.primary),
  );
}