import 'package:flutter_riverpod/legacy.dart';
import '../api/network/api_client.dart';

// 1. The Model: Remains identical for total UI compatibility
class FavoriteItem {
  final String id;
  final String name;
  final double price;
  final double rating;

  FavoriteItem({
    required this.id,
    required this.name,
    required this.price,
    this.rating = 0.0,
  });
}

// 2. The Provider
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<FavoriteItem>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<List<FavoriteItem>> {
  FavoritesNotifier() : super([]) {
    fetchFavorites();
  }

  // Fetches live data from GET api/wishlist
  Future<void> fetchFavorites() async {
    try {
      final response = await apiClient.get('wishlist');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> items = response.data['items'] ?? [];

        state = items.map((item) {
          return FavoriteItem(
            id: item['productId']?.toString() ?? '',
            name: item['productName']?.toString() ?? 'Product',
            price: (item['productPrice'] as num?)?.toDouble() ?? 0.0,
            rating: 0.0,
          );
        }).toList();
      }
    } catch (e) {
      print('Error fetching backend wishlist: $e');
    }
  }

  // Interacts with POST api/wishlist/{productId} and DELETE api/wishlist/{productId}
  Future<void> toggleFavorite(FavoriteItem item) async {
    final isAlreadyFavorite = state.any((i) => i.id == item.id);
    final previousState = state;

    // --- OPTIMISTIC UI UPDATE ---
    if (isAlreadyFavorite) {
      state = state.where((i) => i.id != item.id).toList();
    } else {
      state = [...state, item];
    }

    try {
      if (isAlreadyFavorite) {
        await apiClient.delete('wishlist/${item.id}');
      } else {
        await apiClient.post('wishlist/${item.id}');
      }
      await fetchFavorites();
    } catch (e) {
      print('Backend wishlist sync failed: $e');
      state = previousState; // Graceful rollback on network disruption
    }
  }
}