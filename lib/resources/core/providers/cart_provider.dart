import 'package:flutter_riverpod/legacy.dart';
import 'package:dio/dio.dart';
import '../api/network/api_client.dart';

// =====================================================================
// 1. THE MODEL
// =====================================================================
class CartItem {
  final String id;
  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String? size;
  final String? color;
  final String? productVariantId;

  CartItem({
    required this.id,
    this.productId = '',
    required this.name,
    required this.price,
    this.quantity = 1,
    this.size,
    this.color,
    this.productVariantId,
  });

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      productId: productId,
      name: name,
      price: price,
      quantity: quantity ?? this.quantity,
      size: size,
      color: color,
      productVariantId: productVariantId,
    );
  }
}

// =====================================================================
// 2. THE PROVIDER
// =====================================================================
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]) {
    fetchCart();
  }

  // Fetches live cart from GET api/cart
  Future<void> fetchCart() async {
    try {
      final response = await apiClient.get('cart');
      if (response.statusCode == 200 && response.data != null) {
        _parseAndSetCart(response.data);
      }
    } catch (e) {
      print('Error fetching backend cart: $e');
    }
  }

  // Shared parsing function handling strict conversion formats from server DTO
  void _parseAndSetCart(Map<String, dynamic> data) {
    final List<dynamic> items = data['items'] ?? [];
    state = items.map((item) {
      return CartItem(
        id: item['id']?.toString() ?? '',
        productId: item['productId']?.toString() ?? '',
        name: item['productName']?.toString() ?? 'Unnamed Item',
        price: (item['unitPriceSnapshot'] as num?)?.toDouble() ?? 0.0,
        quantity: (item['quantity'] as num?)?.toInt() ?? 1,
        size: item['variantName']?.toString(),
        color: null,
        productVariantId: item['productVariantId']?.toString(),
      );
    }).toList();
  }

  // Interacts with POST api/cart/items
  // UPDATED: Now returns String? to pass errors to the UI
  Future<String?> addToCart(CartItem item) async {
    final actualProductId = item.productId.isNotEmpty ? item.productId : item.id;

    try {
      final response = await apiClient.post(
        'cart/items',
        data: {
          'productId': actualProductId,
          'productVariantId': item.productVariantId,
          'quantity': 1,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        _parseAndSetCart(response.data);
        return null; // Return null on success
      }
      return 'Failed to add item to cart.';

    } on DioException catch (e) {
      print('Backend failed to add item to cart (DioException): ${e.message}');

      // Check if the backend sent a specific 400 error message (like Out of Stock)
      if (e.response != null) {
        final responseData = e.response?.data;
        if (responseData is Map<String, dynamic> && responseData.containsKey('message')) {
          return responseData['message']; // Returns Mohammed's exact error message
        }
      }
      return 'A network error occurred while adding to cart.';
    } catch (e) {
      print('Backend failed to add item to cart: $e');
      return 'An unexpected error occurred.';
    }
  }

  // Interacts with PATCH api/cart/items/{itemId}
  Future<void> updateQuantity(String itemId, int newQuantity) async {
    if (newQuantity <= 0) {
      await removeFromCart(itemId);
      return;
    }

    try {
      final response = await apiClient.patch(
        'cart/items/$itemId',
        data: {
          'quantity': newQuantity,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        _parseAndSetCart(response.data);
      }
    } catch (e) {
      print('Backend failed to update item quantity: $e');
    }
  }

  // Interacts with DELETE api/cart/items/{itemId}
  Future<void> removeFromCart(String idOrItemId) async {
    String targetLineItemId = idOrItemId;
    for (var item in state) {
      if (item.id == idOrItemId || item.productId == idOrItemId) {
        targetLineItemId = item.id;
        break;
      }
    }

    try {
      final response = await apiClient.delete('cart/items/$targetLineItemId');
      if (response.statusCode == 200 && response.data != null) {
        _parseAndSetCart(response.data);
      }
    } catch (e) {
      print('Backend failed to remove item from cart: $e');
    }
  }

  // Interacts with POST api/cart/coupon
  Future<String?> applyCoupon(String code) async {
    try {
      final response = await apiClient.post(
        'cart/coupon',
        data: {'code': code},
      );

      if (response.statusCode == 200 && response.data != null) {
        _parseAndSetCart(response.data);
        return null; // Success! No error.
      }
      return 'Failed to apply coupon.';

    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        return e.response?.data['message'] ?? 'Invalid coupon code.';
      }
      return 'A network error occurred while applying the coupon.';
    } catch (e) {
      return 'An unexpected error occurred: $e';
    }
  }

  // Interacts with the backend to clear the whole cart
  Future<void> clearCart() async {
    try {
      await apiClient.delete('cart');
      state = [];
    } catch (e) {
      print('Backend failed to clear cart: $e');
      for (var item in state) {
        await removeFromCart(item.id);
      }
      state = [];
    }
  }

  double get totalAmount {
    return state.fold(0, (total, item) => total + (item.price * item.quantity));
  }
}