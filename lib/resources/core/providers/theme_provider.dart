import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ThemeNotifier extends AsyncNotifier<ThemeMode> {

  @override
  Future<ThemeMode> build() async {
    final prefs = await SharedPreferences.getInstance();
    final String savedTheme = prefs.getString('themeMode') ?? 'system';

    switch (savedTheme) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.value == mode) return;

    state = AsyncValue.data(mode);

    try {
      final prefs = await SharedPreferences.getInstance();
      String themeString;
      switch (mode) {
        case ThemeMode.light:
          themeString = 'light';
          break;
        case ThemeMode.dark:
          themeString = 'dark';
          break;
        case ThemeMode.system:
          themeString = 'system';
          break;
      }
      await prefs.setString('themeMode', themeString);
    } catch (e) {
      debugPrint('Failed to save theme: $e');
    }
  }
}

final themeProvider = AsyncNotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new, // The new, simple syntax
);