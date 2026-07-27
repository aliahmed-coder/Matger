import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/theme_provider.dart';
import '../../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final AsyncValue<ThemeMode> themeValue = ref.watch(themeProvider);

    final ThemeMode currentMode;
    if (themeValue.hasValue) {
      currentMode = themeValue.value!;
    } else {
      currentMode = ThemeMode.system;
    }
    // ========================

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.settings ?? 'Settings'),
      ),
      body: ListView(
        children: [
          RadioListTile<ThemeMode>(
            title: Text(l10n?.lightMode ?? 'Light Mode'),
            value: ThemeMode.light,
            groupValue: currentMode,
            onChanged: (value) {
              ref.read(themeProvider.notifier).setThemeMode(value!);
            },
          ),
          RadioListTile<ThemeMode>(
            title: Text(l10n?.darkMode ?? 'Dark Mode'),
            value: ThemeMode.dark,
            groupValue: currentMode,
            onChanged: (value) {
              ref.read(themeProvider.notifier).setThemeMode(value!);
            },
          ),
          RadioListTile<ThemeMode>(
            title: Text(l10n?.systemDefault ?? 'System Default'),
            value: ThemeMode.system,
            groupValue: currentMode,
            onChanged: (value) {
              ref.read(themeProvider.notifier).setThemeMode(value!);
            },
          ),
        ],
      ),
    );
  }
}