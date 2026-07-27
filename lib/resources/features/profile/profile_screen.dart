import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Providers and Localization Imports
import 'package:e_commerce/resources/core/providers/theme_provider.dart';
import 'package:e_commerce/resources/core/providers/locale_provider.dart';
import 'package:e_commerce/resources/core/providers/auth_provider.dart';
import '../../../l10n/app_localizations.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool isLanguageSheetOpen = false;

  void _showLanguageBottomSheet(BuildContext context, String currentLang, WidgetRef ref) {
    final theme = Theme.of(context);

    setState(() => isLanguageSheetOpen = true);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
              const SizedBox(height: 24),
              _buildLanguageOption(
                context: context,
                label: 'English',
                isSelected: currentLang == 'en',
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale('en');
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 12),
              _buildLanguageOption(
                context: context,
                label: 'العربية',
                isSelected: currentLang == 'ar',
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale('ar');
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    ).then((_) {
      setState(() => isLanguageSheetOpen = false);
    });
  }

  Widget _buildLanguageOption({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary.withOpacity(0.06) : Colors.transparent,
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.grey.withOpacity(0.15),
            width: isSelected ? 2.0 : 1.0,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? colorScheme.primary : null,
              ),
            ),
            if (isSelected) Icon(Icons.check_circle_rounded, color: colorScheme.primary, size: 22),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    // Watch our state providers
    final themeState = ref.watch(themeProvider);
    final localeState = ref.watch(localeProvider);

    // Watch Live User Data
    final currentUserState = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n?.myProfile ?? 'My Profile',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- DYNAMIC USER HEADER FETCHED FROM API ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: currentUserState.when(
                data: (user) {
                  final name = user?.fullName ?? l10n?.guestUser ?? 'Guest User';
                  final email = user?.email ?? 'guest@example.com';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey),
                      ),
                      // Edit Profile Button Removed!
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, stack) => Text(l10n?.profileLoadFailed ?? 'Failed to load profile.', style: TextStyle(color: colorScheme.error)),
              ),
            ),
            const SizedBox(height: 24),

            // Account Section
            Text(l10n?.account ?? 'Account', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _buildSettingsGroup(
              theme,
              children: [
                _buildListTile(
                  context: context,
                  icon: Icons.shopping_bag_outlined,
                  title: l10n?.orderHistory ?? 'Order History',
                  onTap: () {
                    context.push('/profile/order-history');
                  },
                ),
                _buildDivider(),
                _buildListTile(
                  context: context,
                  icon: Icons.location_on_outlined,
                  title: l10n?.shippingAddresses ?? 'Shipping Addresses',
                  onTap: () => context.push('/profile/shipping-addresses'),
                ),
                _buildDivider(),
                _buildListTile(
                  context: context,
                  icon: Icons.payment_outlined,
                  title: l10n?.paymentMethods ?? 'Payment Methods',
                  onTap: () {
                    context.push('/profile/payment-methods');
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Settings Section
            Text(l10n?.settings ?? 'Settings', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _buildSettingsGroup(
              theme,
              children: [
                // Push Notifications Toggle Removed!
                themeState.when(
                  data: (themeMode) {
                    final isSystemDark = MediaQuery.of(context).platformBrightness == Brightness.dark;
                    final isDark = themeMode == ThemeMode.dark || (themeMode == ThemeMode.system && isSystemDark);

                    return _buildSwitchTile(
                      context: context,
                      icon: Icons.dark_mode_outlined,
                      title: l10n?.darkMode ?? 'Dark Mode',
                      value: isDark,
                      onChanged: (val) => ref.read(themeProvider.notifier).setThemeMode(val ? ThemeMode.dark : ThemeMode.light),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (err, stack) => const SizedBox.shrink(),
                ),
                _buildDivider(),
                localeState.when(
                  data: (locale) {
                    final currentLangName = locale.languageCode == 'en' ? 'English' : 'العربية';
                    return _buildListTile(
                      context: context,
                      icon: Icons.language_outlined,
                      title: l10n?.language ?? 'Language',
                      trailingText: currentLangName,
                      tileColor: isLanguageSheetOpen ? colorScheme.primary.withOpacity(0.1) : null,
                      onTap: () => _showLanguageBottomSheet(context, locale.languageCode, ref),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (err, s) => const SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  context.go('/login');
                },
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: Text(l10n?.logOut ?? 'Log Out', style: const TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.redAccent)),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(ThemeData theme, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }

  Widget _buildListTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? trailingText,
    required VoidCallback onTap,
    Color? tileColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      tileColor: tileColor,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: colorScheme.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(trailingText, style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600, fontSize: 14)),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: colorScheme.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      value: value,
      onChanged: onChanged,
      activeColor: colorScheme.primary,
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 56, endIndent: 16, color: Colors.grey.withOpacity(0.15));
  }
}