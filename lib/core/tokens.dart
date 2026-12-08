import 'package:flutter/material.dart';

/// Design tokens: black and white.
/// Never hardcode colours, radii or spacing in screens: use these.
///
/// The old brand names (yellow, blue, indigo...) are kept so existing screens
/// still compile, but they now hold black and grey values.
class PbColors {
  PbColors._();

  static const cream = Color(0xFFFFFFFF); // page background
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0A0A0A); // main black

  // Former brand colours, now black / grey.
  static const yellow = Color(0xFF0A0A0A);
  static const blue = Color(0xFF0A0A0A);
  static const indigo = Color(0xFF0A0A0A);
  static const burntOrange = Color(0xFF404040);

  static const orangeTint = Color(0xFFF4F4F4);
  static const purpleTint = Color(0xFFF4F4F4);

  /// Kept so existing code compiles. Both ends are black: no gradients.
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0A0A), Color(0xFF0A0A0A)],
  );

  static const backdrop = Color(0xFFF4F4F4);

  // Red is only for errors.
  static const error = Color(0xFFD92D20);
  static const errorTint = Color(0xFFFFF4F2);

  static const line = Color(0x1F0A0A0A); // black 12%
  static const muted = Color(0x990A0A0A); // black 60%
  static const focusRing = Color(0x140A0A0A); // black 8%
}

class PbRadii {
  PbRadii._();

  static const double button = 99; // pill buttons, as in the new design
  static const double field = 20;
  static const double otpBox = 16;
  static const double thumb = 16;
  static const double row = 22;
  static const double card = 28;
  static const double hero = 30;
  static const double sheetTop = 34;
  static const double chip = 99;

  /// Brand tile radius is 30% of its size.
  static double brandTile(double size) => size * 0.30;
}

class PbSpace {
  PbSpace._();

  static const double screenH = 24;
  static const double buttonHeight = 58;
  static const double inputHeight = 60;
  static const double otpHeight = 62;

  /// Extra lift of the main button on the Phone and Host/User screens, so the
  /// primary button sits higher (easier to reach) and at the same height.
  static const double ctaLift = 40;

  /// Bottom CTA area: top 12, sides 24, bottom 28.
  static const EdgeInsets footer = EdgeInsets.fromLTRB(24, 12, 24, 28);
}

class PbMotion {
  PbMotion._();

  /// cubic-bezier(.2,.8,.2,1) from the HTML
  static const Curve curve = Cubic(0.2, 0.8, 0.2, 1);

  static const Duration screen = Duration(milliseconds: 400);
  static const Duration slide = Duration(milliseconds: 350);
  static const Duration sheet = Duration(milliseconds: 450);
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration card = Duration(milliseconds: 250);

  /// Horizontal travel of the screen transition.
  static const double screenOffset = 44;
}

class PbText {
  PbText._();

  static const String family = 'PlusJakartaSans';

  /// H1: 31sp, w800, height 1.12, letter-spacing -0.035em (= -1.085)
  static const h1 = TextStyle(
    fontFamily: family,
    fontSize: 31,
    fontWeight: FontWeight.w800,
    height: 1.12,
    letterSpacing: -1.085,
    color: PbColors.indigo,
  );

  /// Card title, e.g. "Individual"
  static const cardTitle = TextStyle(
    fontFamily: family,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.38,
    color: PbColors.indigo,
  );

  /// Body: 16sp, height 1.5, muted
  static const body = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: PbColors.muted,
  );

  static const bodySmall = TextStyle(
    fontFamily: family,
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: PbColors.muted,
  );

  static const privacy = TextStyle(
    fontFamily: family,
    fontSize: 13.5,
    fontWeight: FontWeight.w400,
    color: PbColors.muted,
  );

  /// Buttons: 17sp w700, white text on a black button
  static const button = TextStyle(
    fontFamily: family,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: PbColors.cream,
  );

  static const input = TextStyle(
    fontFamily: family,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: PbColors.indigo,
  );

  static const otp = TextStyle(
    fontFamily: family,
    fontSize: 25,
    fontWeight: FontWeight.w700,
    color: PbColors.indigo,
  );

  static const message = TextStyle(
    fontFamily: family,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: PbColors.error,
  );

  /// Links were purple; with no colour left they are underlined instead.
  static const link = TextStyle(
    fontFamily: family,
    fontSize: 14.5,
    fontWeight: FontWeight.w700,
    color: PbColors.ink,
    decoration: TextDecoration.underline,
  );

  static const chip = TextStyle(
    fontFamily: family,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: PbColors.indigo,
  );

  static const tab = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );
}