import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// Material 3 theme built from tokens. Screens inherit this automatically.
ThemeData buildPbTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: PbColors.indigo,
    onPrimary: PbColors.white,
    secondary: PbColors.yellow,
    onSecondary: PbColors.white,
    tertiary: PbColors.blue,
    onTertiary: PbColors.white,
    error: PbColors.error,
    onError: PbColors.white,
    surface: PbColors.cream,
    onSurface: PbColors.ink,
    outline: PbColors.line,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: PbText.family,
    scaffoldBackgroundColor: PbColors.cream,
    canvasColor: PbColors.cream,

    // We draw our own press / ripple feedback, so turn Material's off.
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,

    textTheme: const TextTheme(
      headlineMedium: PbText.h1,
      bodyLarge: PbText.body,
      bodyMedium: PbText.bodySmall,
      labelLarge: PbText.button,
    ).apply(bodyColor: PbColors.ink, displayColor: PbColors.ink),

    appBarTheme: const AppBarTheme(
      backgroundColor: PbColors.cream,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: PbColors.cream,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(PbRadii.sheetTop),
        ),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: PbColors.indigo,
      behavior: SnackBarBehavior.floating,
      contentTextStyle: PbText.button.copyWith(fontSize: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PbRadii.button),
      ),
    ),
  );
}