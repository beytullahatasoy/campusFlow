import 'package:flutter/material.dart';

// Renk, yazı ve bileşen stillerinin tek kaynağı.
abstract final class AppTheme {
  static const navy = Color(0xFF202B55);
  static const red = Color(0xFFB92F39);
  static const gold = Color(0xFFC6A15B);
  static const green = Color(0xFF17663F);
  static const canvas = Color(0xFFFAF8F4);
  static const white = Colors.white;
  static const ink = Color(0xFF211F2C);
  static const muted = Color(0xFF595866);
  static const border = Color(0xFFE8E2D9);
  static const mutedGold = Color(0xFFF4E6CA);
  static const navyTint = Color(0xFFE8ECFA);
  static const redTint = Color(0xFFF7E4E3);
  static const greenTint = Color(0xFFDFF2E8);
  static const greyTint = Color(0xFFECEAEF);

  static const cardRadius = 16.0;
  static const controlRadius = 12.0;

  // Bu genişlikten itibaren alt menü yerine yan menü kullanılır.
  static const wideBreakpoint = 1000.0;

  static final _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(controlRadius),
  );

  static OutlineInputBorder _inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(controlRadius),
        borderSide: BorderSide(color: color, width: width),
      );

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
      titleTextStyle: TextStyle(
        color: navy,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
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
          fontSize: 11.5,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w500,
        ),
      ),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: white,
      indicatorColor: mutedGold,
      selectedIconTheme: IconThemeData(color: navy),
      unselectedIconTheme: IconThemeData(color: muted),
      selectedLabelTextStyle: TextStyle(
        color: navy,
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
      unselectedLabelTextStyle: TextStyle(color: muted, fontSize: 12),
    ),
    cardTheme: CardThemeData(
      color: white,
      margin: EdgeInsets.zero,
      elevation: 1,
      shadowColor: const Color(0x26202B55),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        side: const BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: white,
      // Açık ton: seçili çipte koyu yazı okunaklı kalır.
      selectedColor: navyTint,
      checkmarkColor: navy,
      side: const BorderSide(color: border),
      shape: _controlShape,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: _controlShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        side: const BorderSide(color: Color(0xFFB9B4C4)),
        shape: _controlShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: _controlShape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: white,
      border: _inputBorder(const Color(0xFF817E8A)),
      enabledBorder: _inputBorder(const Color(0xFF817E8A)),
      focusedBorder: _inputBorder(navy, 2),
      errorBorder: _inputBorder(red),
      focusedErrorBorder: _inputBorder(red, 2),
      errorMaxLines: 3,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: _controlShape,
    ),
  );
}
