import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/providers/cart_provider.dart';

class ScaffoldWithNavBar extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the cart items length
    final cartItems = ref.watch(cartProvider);
    final cartItemCount = cartItems.fold(0, (sum, item) => sum + item.quantity);

    // 2. Get the current theme's color palette & localization strings SAFELY
    final colorScheme = Theme.of(context).colorScheme;

    // --- FIXED: Removed the '!' to prevent crashes during routing transitions ---
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n?.navHome ?? 'Home', // Safe fallback
          ),

          // 3. Cart Destination with the Secondary Color Badge
          NavigationDestination(
            icon: Badge(
              backgroundColor: colorScheme.secondary,
              textColor: colorScheme.onSecondary,
              isLabelVisible: cartItemCount > 0,
              label: Text(cartItemCount.toString()),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              backgroundColor: colorScheme.secondary,
              textColor: colorScheme.onSecondary,
              isLabelVisible: cartItemCount > 0,
              label: Text(cartItemCount.toString()),
              child: const Icon(Icons.shopping_cart),
            ),
            label: l10n?.navCart ?? 'Cart', // Safe fallback
          ),

          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            selectedIcon: const Icon(Icons.favorite),
            label: l10n?.navFavorites ?? 'Favorites', // Safe fallback
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n?.navProfile ?? 'Profile', // Safe fallback
          ),
        ],
      ),
    );
  }
}