import 'package:flutter/material.dart';

const athoxPurple = Color(0xFF5B16E8);
const athoxMuted = Color(0xFFAAAAAF);
const athoxSurface = Color(0xFF111113);

ThemeData athoxTheme() {
  final scheme = const ColorScheme.dark(
    primary: athoxPurple,
    onPrimary: Colors.white,
    secondary: Colors.white,
    onSecondary: Colors.black,
    primaryContainer: athoxPurple,
    onPrimaryContainer: Colors.white,
    secondaryContainer: athoxPurple,
    onSecondaryContainer: Colors.white,
    surface: athoxSurface,
    onSurface: Colors.white,
    error: Colors.white,
    onError: Colors.black,
    outline: Color(0xFF414145),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.black,
    visualDensity: VisualDensity.standard,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.black,
      surfaceTintColor: Colors.transparent,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w300,
        letterSpacing: -1,
      ),
      headlineMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w300,
        letterSpacing: -.6,
      ),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(fontSize: 17, height: 1.5),
      bodyMedium: TextStyle(fontSize: 15, height: 1.5),
      bodySmall: TextStyle(fontSize: 13, height: 1.45, color: athoxMuted),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: athoxSurface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF414145)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.black,
      indicatorColor: athoxPurple,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStatePropertyAll(IconThemeData(color: Colors.white)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Colors.white,
      contentTextStyle: TextStyle(color: Colors.black),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF28282C),
      thickness: 1,
    ),
  );
}
