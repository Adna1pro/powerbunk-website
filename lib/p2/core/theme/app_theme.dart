// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tokens.dart';

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Tk.primary,
      primary: Tk.primary,
      secondary: Tk.purple,
      surface: Tk.surface,
    ),
    scaffoldBackgroundColor: Tk.surface,
  );
  OutlineInputBorder b(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(Tk.rInput),
        borderSide: BorderSide(color: c, width: 1.5),
      );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: Tk.text, displayColor: Tk.text),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Tk.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: GoogleFonts.inter(fontSize: 15, color: Tk.disabled),
      enabledBorder: b(Tk.border),
      focusedBorder: b(Tk.primary),
      border: b(Tk.border),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Tk.primary),
  );
}
