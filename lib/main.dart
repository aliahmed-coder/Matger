// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_commerce/resources/features/router/app_router.dart';
import 'package:e_commerce/resources/core/api/network/api_client.dart';
import 'package:e_commerce/l10n/app_localizations.dart';
import 'package:e_commerce/resources/core/providers/locale_provider.dart'; // Added
import 'package:e_commerce/resources/core/providers/theme_provider.dart';   // Added

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final savedToken = prefs.getString('auth_token');

  if (savedToken != null) {
    apiClient.dio.options.headers['Authorization'] = 'Bearer $savedToken';
  }

  runApp(const ProviderScope(child: MyApp()));
}

// --- Changed to ConsumerWidget to listen to Locale and Theme changes live ---
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch settings providers
    final themeValue = ref.watch(themeProvider);
    final localeValue = ref.watch(localeProvider);

    // Provide safe defaults if the async data hasn't loaded yet
    final currentTheme = themeValue.value ?? ThemeMode.system;
    final currentLocale = localeValue.value ?? const Locale('en');

    return MaterialApp.router(
      title: 'MATGER E-Commerce',
      debugShowCheckedModeBanner: false,

      // Dynamic Theme Configuration
      themeMode: currentTheme,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0C3C91), brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0C3C91), brightness: Brightness.dark),
        useMaterial3: true,
      ),

      // Dynamic Locale Configuration
      locale: currentLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      // App Router
      routerConfig: appRouter,
    );
  }
}