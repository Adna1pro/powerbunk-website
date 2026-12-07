// lib/core/theme/tokens.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Tk {
  static const primary = Color(0xFFFF003F);
  static const secondary = Color(0xFF870630);
  static const purple = Color(0xFF6000FF);
  static const indigo = Color(0xFF363E56);
  static const text = Color(0xFF111827);
  static const text2 = Color(0xFF6B7280);
  static const inactive = Color(0xFF6E7385);
  static const border = Color(0xFFE5E7EB);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFF8F9FA);
  static const disabled = Color(0xFFB0B3BB);

  static const cta = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, purple],
  );

  static const rCard = 20.0;
  static const rInput = 16.0;
  static const rPill = 99.0;
  static const rSheet = 28.0;
  static const padH = 20.0;
  static const gapSection = 26.0;
  static const gapCard = 12.0;
}

class Ts {
  static TextStyle get h1 => GoogleFonts.inter(
      fontSize: 29, fontWeight: FontWeight.w800, letterSpacing: -0.6, color: Tk.text);
  static TextStyle get section =>
      GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: Tk.text);
  static TextStyle get cardTitle =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Tk.text);
  static TextStyle get body =>
      GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w400, color: Tk.text);
  static TextStyle get hint =>
      GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: Tk.text2);
  static TextStyle get cta =>
      GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white);
}
