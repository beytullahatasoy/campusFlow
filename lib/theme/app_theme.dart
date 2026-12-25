import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const navy = Color(0xFF202B55);
  static const red = Color(0xFFB92F39);
  static const gold = Color(0xFFC6A15B);
  static const canvas = Color(0xFFFAF8F4);
  static const white = Colors.white;
  static const ink = Color(0xFF211F2C);
  static const muted = Color(0xFF595866);
  static const border = Color(0xFFE8E2D9);
  static const mutedGold = Color(0xFFF4E6CA);

  static const cardRadius = 20.0;
  static const controlRadius = 12.0;

  static final light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(seedColor: navy).copyWith(
      primary: navy,
      onPrimary: white,
      secondary: red,
      onSecondary: white,
      tertiary: gold,
      onTertiary: navy,
      surface: white,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: border,
      error: red,
      onError: white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: navy,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 69,
      backgroundColor: white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: mutedGold,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? navy : muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected) ? navy : muted,
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w500,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: white,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        side: const BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        side: const BorderSide(color: navy),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
        borderSide: const BorderSide(color: Color(0xFF817E8A)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
        borderSide: const BorderSide(color: navy, width: 2),
      ),
      errorMaxLines: 2,
    ),
  );
}
