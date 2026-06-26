// lib/resources/features/product_details/product_details_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/providers/favorites_provider.dart';
import '../../core/providers/products_provider.dart'; // Import details provider
import 'product_reviews_section.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  String? selectedSize;
  Color? selectedColor;
  int _currentImageIndex = 0;

  // Helper utility method to parse arbitrary color string representations to Flutter hex objects safely
  Color _parseColor(String colorName) {
    final lower = colorName.toLowerCase().trim();
    if (lower == 'black') return Colors.black;
    if (lower == 'bluegrey' || lower == 'blue grey' || lower == 'grey') return Colors.blueGrey;
    if (lower == 'brown') return Colors.brown;
    if (lower == 'red' || lower == 'redaccent') return Colors.redAccent;
    if (lower == 'white') return Colors.white;
    if (lower == 'blue') return Colors.blue;
    if (lower == 'green') return Colors.green;

    // Fallback logic for hexadecimal strings from backend like #FFFFFF or FFFFAF
    if (lower.startsWith('#') && lower.length == 7) {
      final hexNum = int.tryParse(lower.substring(1), radix: 16);
      if (hexNum != null) return Color(0xFF000000 + hexNum);
    }
    return Colors.grey; // Default safe color block
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final String productId = widget.product['id']?.toString() ?? '';

    // Read local/passed state fields for rapid initial rendering
    final String initialName = widget.product['name']?.toString() ?? 'Loading Product...';
    final double initialPrice = widget.product['price'] is num
        ? (widget.product['price'] as num).toDouble()
        : double.tryParse(widget.product['price']?.toString() ?? '') ?? 0.0;
    final double initialRating = widget.product['rating'] is num
        ? (widget.product['rating'] as num).toDouble()
        : double.tryParse(widget.product['rating']?.toString() ?? '') ?? 0.0;
    final int initialReviewsCount = widget.product['reviewsCount'] is num
        ? (widget.product['reviewsCount'] as num).toInt()
        : int.tryParse(widget.product['reviewsCount']?.toString() ?? '') ?? 0;

    // Async watch on complete details payload from backend server
    final detailedProductAsync = ref.watch(productDetailsProvider(productId));

    final favorites = ref.watch(favoritesProvider);
    final isFav = favorites.any((fav) => fav.id == productId);

    return detailedProductAsync.when(
      loading: () => _buildDetailsContent(
        context: context,
        theme: theme,
        colorScheme: colorScheme,
        l10n: l10n,
        name: initialName,
        price: initialPrice,
        rating: initialRating,
        reviewsCount: initialReviewsCount,
        description: 'Loading detailed overview from store...',
        images: widget.product['imageUrl'] != null ? [widget.product['imageUrl'].toString()] : [],
        availableSizes: [],
        availableColors: [],
        isFav: isFav,
        productId: productId,
      ),
      error: (err, stack) => _buildDetailsContent(
        context: context,
        theme: theme,
        colorScheme: colorScheme,
        l10n: l10n,
        name: initialName,
        price: initialPrice,
        rating: initialRating,
        reviewsCount: initialReviewsCount,
        description: 'Failed to synchronize with server description details.',
        images: widget.product['imageUrl'] != null ? [widget.product['imageUrl'].toString()] : [],
        availableSizes: [],
        availableColors: [],
        isFav: isFav,
        productId: productId,
      ),
      data: (backendJson) {
        // --- 1. PARSE SERVER ATTRIBUTES ---
        final String realName = backendJson['name']?.toString() ?? initialName;
        final String realDescription = backendJson['description']?.toString() ??
            backendJson['summary']?.toString() ??
            'No description available for this product.';

        final double realPrice = (backendJson['effectivePrice'] as num?)?.toDouble() ??
            (backendJson['price'] as num?)?.toDouble() ??
            initialPrice;

        final double realRating = (backendJson['averageRating'] as num?)?.toDouble() ??
            initialRating;

        final int realReviewsCount = (backendJson['reviewsCount'] as num?)?.toInt() ??
            initialReviewsCount;

        // --- 2. EXTRACT LIVE CAROUSEL IMAGES FROM SERVER ARRAY ---
        List<String> imageList = [];
        if (backendJson['images'] != null && backendJson['images'] is List) {
          for (var img in backendJson['images']) {
            if (img is Map && img['url'] != null) {
              imageList.add(img['url'].toString());
            }
          }
        }
        if (imageList.isEmpty && backendJson['imageUrl'] != null) {
          imageList.add(backendJson['imageUrl'].toString());
        }
        if (imageList.isEmpty) {
          imageList.add(''); // Fallback icon trigger placeholder
        }

        // --- 3. DYNAMICALLY EXTRACT VARIANTS FROM BACKEND ---
        List<String> parsedSizes = [];
        List<Color> parsedColors = [];

        if (backendJson['variants'] != null && backendJson['variants'] is List) {
          final List variantsList = backendJson['variants'];
          for (var variant in variantsList) {
            if (variant is Map) {
              // Extract size properties if they exist
              if (variant['size'] != null) {
                final s = variant['size'].toString().trim();
                if (s.isNotEmpty && !parsedSizes.contains(s)) parsedSizes.add(s);
              }
              // Extract color properties if they exist
              if (variant['color'] != null) {
                final cName = variant['color'].toString().trim();
                if (cName.isNotEmpty) {
                  final colorWidget = _parseColor(cName);
                  if (!parsedColors.contains(colorWidget)) parsedColors.add(colorWidget);
                }
              }
            }
          }
        }

        // Alternative fallback pattern matching if backend uses explicit options arrays instead of flat variants list
        if (parsedSizes.isEmpty && backendJson['sizes'] != null && backendJson['sizes'] is List) {
          parsedSizes = (backendJson['sizes'] as List).map((e) => e.toString()).toList();
        }
        if (parsedColors.contains(Colors.grey) && parsedColors.length == 1 && parsedSizes.isEmpty && backendJson['colors'] != null && backendJson['colors'] is List) {
          parsedColors = (backendJson['colors'] as List).map((e) => _parseColor(e.toString())).toList();
        }

        return _buildDetailsContent(
          context: context,
          theme: theme,
          colorScheme: colorScheme,
          l10n: l10n,
          name: realName,
          price: realPrice,
          rating: realRating,
          reviewsCount: realReviewsCount,
          description: realDescription,
          images: imageList,
          availableSizes: parsedSizes,
          availableColors: parsedColors,
          isFav: isFav,
          productId: productId,
        );
      },
    );
  }

  // Abstracted widget UI drawing logic to isolate structure and map values reliably
  Widget _buildDetailsContent({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required AppLocalizations l10n,
    required String name,
    required double price,
    required double rating,
    required int reviewsCount,
    required String description,
    required List<String> images,
    required List<String> availableSizes,
    required List<Color> availableColors,
    required bool isFav,
    required String productId,
  }) {
    // Flag validation metrics to automatically match product dependencies
    final bool hasSizes = availableSizes.isNotEmpty;
    final bool hasColors = availableColors.isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: theme.cardColor.withOpacity(0.8),
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: colorScheme.onSurface),
              onPressed: () => context.pop(),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: theme.cardColor.withOpacity(0.8),
              child: IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : colorScheme.onSurface,
                ),
                onPressed: () {
                  ref.read(favoritesProvider.notifier).toggleFavorite(
                    FavoriteItem(
                      id: productId,
                      name: name,
                      price: price,
                      rating: rating,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Column(
        children: [
          // Image Slider UI Core Container block
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                PageView.builder(
                  onPageChanged: (index) {
                    setState(() {
                      _currentImageIndex = index;
                    });
                  },
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    final imgUrl = images[index];
                    final bgColors = [
                      colorScheme.secondaryContainer,
                      colorScheme.secondaryContainer.withOpacity(0.7),
                      colorScheme.secondaryContainer.withOpacity(0.4),
                    ];

                    return Container(
                      width: double.infinity,
                      decoration: BoxDecoration(color: bgColors[index % bgColors.length]),
                      child: SafeArea(
                        child: Center(
                          child: imgUrl.isNotEmpty
                              ? Image.network(
                            imgUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(Icons.shopping_bag_outlined, size: 150, color: colorScheme.secondary),
                          )
                              : Icon(Icons.shopping_bag_outlined, size: 150, color: colorScheme.secondary),
                        ),
                      ),
                    );
                  },
                ),
                if (images.length > 1)
                  Positioned(
                    bottom: 40,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(images.length, (index) {
                        final isSelected = _currentImageIndex == index;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isSelected ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isSelected ? colorScheme.primary : Colors.grey.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                  ),
              ],
            ),
          ),

          // Technical Details & Specific Options sheet
          Expanded(
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          '\$${price.toStringAsFixed(2)}',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '$rating ${l10n.reviewsCount(reviewsCount.toString())}',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),

                    // Conditionally display Size layout only if present on server side
                    if (hasSizes) ...[
                      const SizedBox(height: 24),
                      Text(l10n.selectSize, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: availableSizes.map((size) {
                          final isSelected = selectedSize == size;
                          return GestureDetector(
                            onTap: () => setState(() => selectedSize = size),
                            child: Container(
                              margin: const EdgeInsetsDirectional.only(end: 12),
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: isSelected ? colorScheme.primary : theme.cardColor,
                                border: Border.all(color: isSelected ? colorScheme.primary : Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  size,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    // Conditionally display Color selection choices only if variants exist
                    if (hasColors) ...[
                      const SizedBox(height: 24),
                      Text(l10n.selectColor, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: availableColors.map((color) {
                          final isSelected = selectedColor == color;
                          return GestureDetector(
                            onTap: () => setState(() => selectedColor = color),
                            child: Container(
                              margin: const EdgeInsetsDirectional.only(end: 12),
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(color: isSelected ? colorScheme.primary : Colors.transparent, width: 3),
                                boxShadow: [
                                  if (isSelected)
                                    BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, spreadRadius: 2)
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 24),
                    Text(l10n.description, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.5, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 32),
                    const Divider(height: 1),
                    const SizedBox(height: 24),
                    ProductReviewsSection(productId: productId.isEmpty ? 'dummy-id' : productId),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.cardColor,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    if ((hasSizes && selectedSize == null) || (hasColors && selectedColor == null)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.selectSizeAndColorValidation), backgroundColor: colorScheme.error),
                      );
                      return;
                    }

                    String localizedColorName = 'Default';
                    if (selectedColor != null) {
                      localizedColorName = l10n.colorCustom;
                      if (selectedColor == Colors.black) localizedColorName = l10n.colorBlack;
                      if (selectedColor == Colors.blueGrey) localizedColorName = l10n.colorGrey;
                      if (selectedColor == Colors.brown) localizedColorName = l10n.colorBrown;
                      if (selectedColor == Colors.redAccent) localizedColorName = l10n.colorRed;
                    }

                    final errorMessage = await ref.read(cartProvider.notifier).addToCart(
                      CartItem(
                        id: productId,
                        name: name,
                        price: price,
                        size: selectedSize ?? 'Standard',
                        color: localizedColorName,
                      ),
                    );

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();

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
                                '$name ${l10n.addedToCart}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      );
                      context.pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: colorScheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    '${l10n.addToCart} | \$${price.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}