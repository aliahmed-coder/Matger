import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleNotifier extends AsyncNotifier<Locale> {
  @override
  Future<Locale> build() async {
    final prefs = await SharedPreferences.getInstance();
    final String savedLanguage = prefs.getString('languageCode') ?? 'en';
    return Locale(savedLanguage);
  }

  Future<void> setLocale(String languageCode) async {
    if (state.value?.languageCode == languageCode) return;

    state = AsyncValue.data(Locale(languageCode));

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('languageCode', languageCode);
    } catch (e) {
      debugPrint('Failed to save language: $e');
    }
  }
}

final localeProvider = AsyncNotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);