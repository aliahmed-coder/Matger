import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the favorites list
    final favorites = ref.watch(favoritesProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // --- FIXED: Safe null check fallback to prevent crashes ---
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n?.savedItems ?? 'Saved Items', // Safe fallback
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(favoritesProvider.notifier).fetchFavorites(),
        child: favorites.isEmpty
            ? ListView(
                // Scrollable so the empty state can still be pulled to refresh.
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),
                  Icon(Icons.favorite_border, size: 100, color: colorScheme.secondary),
                  const SizedBox(height: 24),
                  Text(
                    l10n?.noFavoritesYet ?? 'No favorites yet', // Safe fallback
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      l10n?.emptyFavoritesSubtitle ?? 'Tap the heart on a product to save it.', // Safe fallback
                      style: TextStyle(color: colorScheme.secondary),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final item = favorites[index];
                  return _buildFavoriteItemCard(context, ref, item, theme, colorScheme, l10n);
                },
              ),
      ),
    );
  }

  Widget _buildFavoriteItemCard(
    BuildContext context,
    WidgetRef ref,
    FavoriteItem item,
    ThemeData theme,
    ColorScheme colorScheme,
    AppLocalizations? l10n, // --- FIXED: Made nullable ---
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          // Image Placeholder Panel
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.shopping_bag_outlined, color: colorScheme.secondary),
          ),
          const SizedBox(width: 16),

          // Item Details Context
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${item.price}',
                  style: theme.textTheme.titleMedium?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // Dynamic Action Control Group
          Column(
            children: [
              // Remove from favorites
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.redAccent),
                onPressed: () {
                  ref.read(favoritesProvider.notifier).toggleFavorite(item);
                },
              ),
              // Quick add to cart
              IconButton(
                icon: Icon(Icons.add_shopping_cart, color: colorScheme.primary),
                onPressed: () {
                  ref.read(cartProvider.notifier).addToCart(CartItem(id: item.id, name: item.name, price: item.price));

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${item.name} ${l10n?.addedToCart ?? "added to cart!"}'), // Safe fallback
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
