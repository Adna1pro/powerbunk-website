// lib/p2/core/theme/tokens.dart
import 'package:flutter/material.dart';

/// Phase 2 tokens, now black and white. Old names are kept so existing
/// screens compile; only the values changed.
class Tk {
  static const primary = Color(0xFF0A0A0A);
  static const secondary = Color(0xFF404040);
  static const purple = Color(0xFF0A0A0A);
  static const indigo = Color(0xFF0A0A0A);
  static const text = Color(0xFF0A0A0A);
  static const text2 = Color(0xFF6B6B6B);
  static const inactive = Color(0xFF8A8A8A);
  static const border = Color(0xFFE5E5E5);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFF4F4F4);
  static const disabled = Color(0xFFB5B5B5);

  /// Was a red-to-purple gradient. Now solid black (both ends the same).
  static const cta = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, primary],
  );

  static const rCard = 20.0;
  static const rInput = 16.0;
  static const rPill = 99.0;
  static const rSheet = 28.0;
  static const padH = 20.0;
  static const gapSection = 26.0;
  static const gapCard = 12.0;
}

/// Text styles, all in Plus Jakarta Sans.
class Ts {
  static const String _f = 'PlusJakartaSans';

  static TextStyle get h1 => const TextStyle(
      fontFamily: _f,
      fontSize: 29,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
      color: Tk.text);
  static TextStyle get section => const TextStyle(
      fontFamily: _f,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: Tk.text);
  static TextStyle get cardTitle => const TextStyle(
      fontFamily: _f,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Tk.text);
  static TextStyle get body => const TextStyle(
      fontFamily: _f,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: Tk.text);
  static TextStyle get hint => const TextStyle(
      fontFamily: _f,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: Tk.text2);
  static TextStyle get cta => const TextStyle(
      fontFamily: _f,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: Colors.white);
}