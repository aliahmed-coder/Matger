import 'package:flutter/material.dart';

// ==========================================
// 1. LIGHT THEME CONFIGURATION
// ==========================================
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Off-white background
  cardColor: Colors.white,

  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: Brightness.light,
    primary: Colors.deepPurple,
    onPrimary: Colors.white,
    secondary: Colors.grey.shade600,
    secondaryContainer: Colors.grey.shade200,
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    centerTitle: false,
    iconTheme: IconThemeData(color: Colors.black),
  ),
);

// ==========================================
// 2. DARK THEME CONFIGURATION
// ==========================================
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF121212), // Deep dark background
  cardColor: const Color(0xFF1E1E1E), // Darker grey card surface

  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.deepPurple,
    brightness: Brightness.dark,
    primary: Colors.deepPurpleAccent,
    onPrimary: Colors.black,
    secondary: Colors.grey.shade400,
    secondaryContainer: const Color(0xFF2C2C2C),
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    centerTitle: false,
    iconTheme: IconThemeData(color: Colors.white),
  ),
);