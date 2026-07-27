// lib/resources/features/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Core Providers & Models
import '../../../l10n/app_localizations.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/favorites_provider.dart';
import '../../core/providers/products_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Track selected category by text name instead of a hardcoded index
  String selectedCategoryName = 'All';

  // Search Query State
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final discoverText = l10n?.discover ?? 'Discover';
    final searchHintText = l10n?.searchHint ?? 'Search...';
    final noProductsFoundText = l10n?.noProductsFound ?? 'No products found';
    final tryAdjustingSearchText = l10n?.tryAdjustingSearch ?? 'Try adjusting your search filters';
    final addedToCartText = l10n?.addedToCart ?? 'added to cart';

    // 1. Watch both the products AND the dynamic categories from your backend
    final catalogAsync = ref.watch(productsCatalogProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          discoverText,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Optimized Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.trim(); // Trims spaces so it searches cleaner!
                  });
                },
                decoration: InputDecoration(
                  hintText: searchHintText,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: theme.cardColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ),

            // 2. Categories Horizontal Scroll (Pulled from Backend!)
            SizedBox(
              height: 40,
              child: categoriesAsync.when(
                loading: () => const Center(
                  child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (err, stack) => const SizedBox.shrink(), // Hides silently if broken
                data: (backendCategories) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: backendCategories.length,
                    itemBuilder: (context, index) {
                      final categoryName = backendCategories[index];
                      final isSelected = selectedCategoryName == categoryName;

                      // Display localized string if it matches a known core category, else use backend name
                      String displayLabel = categoryName;
                      if (categoryName == 'All') displayLabel = l10n?.categoryAll ?? 'All';
                      if (categoryName == 'Shoes') displayLabel = l10n?.categoryShoes ?? 'Shoes';
                      if (categoryName == 'Apparel') displayLabel = l10n?.categoryApparel ?? 'Apparel';
                      if (categoryName == 'Accessories') displayLabel = l10n?.categoryAccessories ?? 'Accessories';
                      if (categoryName == 'Electronics') displayLabel = l10n?.categoryElectronics ?? 'Electronics';

                      return Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: ChoiceChip(
                          labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          padding: EdgeInsets.zero,
                          label: Text(displayLabel),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedCategoryName = categoryName; // Update filter
                            });
                          },
                          selectedColor: colorScheme.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // 3. Products Grid / Empty States Layout
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(productsCatalogProvider);
                  ref.invalidate(categoriesProvider);
                  // Awaited so the spinner stays up until the catalogue is
                  // actually back, rather than snapping away immediately.
                  await ref.read(productsCatalogProvider.future);
                },
                child: catalogAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off, size: 60, color: colorScheme.secondary),
                        const SizedBox(height: 16),
                        Text(l10n?.catalogLoadFailed ?? 'Error loading catalog', style: theme.textTheme.titleLarge),
                        TextButton(
                          onPressed: () {
                            ref.invalidate(productsCatalogProvider);
                            ref.invalidate(categoriesProvider);
                          },
                          child: Text(l10n?.retry ?? 'Retry'),
                        ),
                      ],
                    ),
                  ),
                  data: (products) {
                    // Cast dynamic models safely to maps to extract category data easily
                    final liveProductsMaps = products.map((p) {
                      try {
                        return (p as dynamic).toMap();
                      } catch (_) {
                        return {'name': 'Unknown', 'category': 'General'};
                      }
                    }).toList();

                    final filteredProducts = liveProductsMaps.where((product) {
                      final category = (product['category']?.toString() ?? 'General');

                      final isCategoryMatch =
                          selectedCategoryName == 'All' || category.toLowerCase() == selectedCategoryName.toLowerCase();

                      final isSearchMatch =
                          searchQuery.isEmpty ||
                          (product['name'] ?? '').toString().toLowerCase().contains(searchQuery.toLowerCase());

                      return isCategoryMatch && isSearchMatch;
                    }).toList();

                    if (filteredProducts.isEmpty) {
                      // A ListView rather than a Center so the empty state can
                      // still be pulled down — that's exactly when a shopper
                      // wants to retry.
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 80),
                          Icon(Icons.search_off, size: 80, color: colorScheme.secondary),
                          const SizedBox(height: 16),
                          Text(
                            noProductsFoundText,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tryAdjustingSearchText,
                            style: TextStyle(color: colorScheme.secondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      );
                    }

                    return GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.7,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        return _buildProductCard(product, theme, colorScheme, addedToCartText);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Extracted widget for the Product Card
  Widget _buildProductCard(
    Map<String, dynamic> product,
    ThemeData theme,
    ColorScheme colorScheme,
    String addedToCartText,
  ) {
    final String productName = product['name']?.toString() ?? 'Unnamed Product';
    final String productId = product['id']?.toString() ?? '';

    final double productPrice = product['price'] is num
        ? (product['price'] as num).toDouble()
        : double.tryParse(product['price']?.toString() ?? '') ?? 0.0;

    final double productRating = product['rating'] is num
        ? (product['rating'] as num).toDouble()
        : double.tryParse(product['rating']?.toString() ?? '') ?? 0.0;

    return GestureDetector(
      onTap: () {
        context.push('/product_details', extra: product);
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    width: double.infinity,
                    child: product['imageUrl'] != null && product['imageUrl'].toString().isNotEmpty
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            child: Image.network(
                              product['imageUrl'].toString(),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(Icons.shopping_bag_outlined, size: 50, color: colorScheme.secondary),
                            ),
                          )
                        : Center(child: Icon(Icons.shopping_bag_outlined, size: 50, color: colorScheme.secondary)),
                  ),
                  PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: CircleAvatar(
                      backgroundColor: theme.cardColor,
                      radius: 16,
                      child: Consumer(
                        builder: (context, ref, child) {
                          final favorites = ref.watch(favoritesProvider);
                          final isFav = favorites.any((fav) => fav.id == productId);

                          return IconButton(
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              size: 18,
                              color: isFav ? Colors.redAccent : colorScheme.primary,
                            ),
                            onPressed: () {
                              ref
                                  .read(favoritesProvider.notifier)
                                  .toggleFavorite(
                                    FavoriteItem(
                                      id: productId,
                                      name: productName,
                                      price: productPrice,
                                      rating: productRating,
                                    ),
                                  );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$$productPrice',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Consumer(
                        builder: (context, ref, child) {
                          return IconButton(
                            icon: Icon(Icons.add_shopping_cart, size: 20, color: colorScheme.primary),
                            onPressed: () async {
                              // 1. Call the updated addToCart and wait for result strings
                              final errorMessage = await ref
                                  .read(cartProvider.notifier)
                                  .addToCart(CartItem(id: productId, name: productName, price: productPrice));

                              // 2. Safely verify context context hasn't unmounted before displaying overlays
                              if (!context.mounted) return;

                              // 3. Clear existing snacks to ensure snappy feedback
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();

                              // 4. Evaluate responses and serve customized feedback structures
                              if (errorMessage != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Colors.redAccent,
                                    behavior: SnackBarBehavior.floating,
                                    content: Row(
                                      children: [
                                        const Icon(Icons.error_outline, color: Colors.white),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            errorMessage,
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: Colors.green,
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 2),
                                    content: Row(
                                      children: [
                                        const Icon(Icons.check_circle_outline, color: Colors.white),
                                        const SizedBox(width: 12),
                                        Text(
                                          '$productName $addedToCartText',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
