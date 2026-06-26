import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../api/models/order_model.dart';
// Import the global API Client to make real network requests
import 'package:e_commerce/resources/core/api/network/api_client.dart';

// =====================================================================
// 1. LIVE ORDER HISTORY PROVIDER
// =====================================================================
final orderHistoryProvider = FutureProvider<List<OrderModel>>((ref) async {
  try {
    print('--- FETCHING REAL ORDER HISTORY FROM BACKEND ---');
    final response = await apiClient.get('orders');
    print('--- ORDERS FETCH SUCCESS ---');

    if (response.data is Map<String, dynamic>) {
      final List itemsList = response.data['items'] ?? [];
      return itemsList.map((e) => OrderModel.fromJson(e)).toList();
    } else if (response.data is List) {
      final List itemsList = response.data as List;
      return itemsList.map((e) => OrderModel.fromJson(e)).toList();
    }
    return [];
  } catch (e) {
    print('--- ORDERS FETCH FAILED ---');
    print('Error details: $e');
    return [];
  }
});

// =====================================================================
// 2. ORDER PLACEMENT STATE MANAGEMENT (Server Cart Sync Included)
// =====================================================================

enum OrderPlacementStatus { idle, loading, success, error }

class OrderPlacementState {
  final OrderPlacementStatus status;
  final String? errorMessage;
  final String? createdOrderNumber;

  OrderPlacementState({
    this.status = OrderPlacementStatus.idle,
    this.errorMessage,
    this.createdOrderNumber,
  });
}

class OrderPlacementNotifier extends StateNotifier<OrderPlacementState> {
  OrderPlacementNotifier() : super(OrderPlacementState());

  // Helper method to generate a unique v4 GUID/UUID for the Idempotency-Key
  String _generateSecureUuid() {
    final random = Random.secure();
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.split('').map((char) {
      if (char == 'x') {
        return random.nextInt(16).toRadixString(16);
      } else if (char == 'y') {
        return (random.nextInt(4) + 8).toRadixString(16);
      } else {
        return char;
      }
    }).join();
  }

  // Helper method to create a unique composite key for mapping
  String _getCompositeKey(String productId, String? variantId) {
    return '${productId}_${variantId ?? "null"}';
  }

  // Helper method to exactly sync local items to the backend cart
  Future<void> _syncCartWithBackend(List<Map<String, dynamic>> localItems) async {
    print('--- STARTING PRE-CHECKOUT CART SYNC ---');

    // 1. Get current backend cart
    final cartResponse = await apiClient.get('cart');
    final List backendItems = cartResponse.data['items'] ?? [];

    // Create lookup maps using the composite key (productId + productVariantId)
    final backendItemsMap = <String, Map<String, dynamic>>{};
    for (var item in backendItems) {
      final key = _getCompositeKey(item['productId'], item['productVariantId']);
      backendItemsMap[key] = item;
    }

    final localItemsMap = <String, Map<String, dynamic>>{};
    for (var item in localItems) {
      // NOTE: Ensure your local Flutter cart uses 'productVariantId' to store this!
      final key = _getCompositeKey(item['productId'], item['productVariantId']);
      localItemsMap[key] = item;
    }

    // 2. DELETE backend items that are no longer in the local cart
    for (var backendItem in backendItems) {
      final key = _getCompositeKey(backendItem['productId'], backendItem['productVariantId']);
      final cartItemId = backendItem['id']; // Must use the cart row ID for operations!

      if (!localItemsMap.containsKey(key)) {
        print('Deleting removed item from backend cart: $cartItemId (Product: ${backendItem['productId']})');
        await apiClient.delete('cart/items/$cartItemId');
      }
    }

    // 3. POST new items OR PATCH changed quantities
    for (var localItem in localItems) {
      final productId = localItem['productId'];
      final variantId = localItem['productVariantId'];
      final localQty = localItem['quantity'];

      final key = _getCompositeKey(productId, variantId);

      if (backendItemsMap.containsKey(key)) {
        // Item exists in backend, check if quantity needs updating
        final backendItem = backendItemsMap[key]!;
        final backendQty = backendItem['quantity'];
        final cartItemId = backendItem['id'];

        if (localQty != backendQty) {
          print('Updating item quantity in backend cart: $cartItemId to $localQty');
          await apiClient.patch('cart/items/$cartItemId', data: {"quantity": localQty});
        }
      } else {
        // Item is completely missing in backend, add it
        print('Adding new item to backend cart: $productId (Variant: $variantId)');
        await apiClient.post('cart/items', data: {
          "productId": productId,
          "productVariantId": variantId,
          "quantity": localQty,
        });
      }
    }
    print('--- CART SYNC COMPLETE ---');
  }

  Future<bool> submitOrder({
    required String addressId,
    required String shippingMethodId,
    required List<Map<String, dynamic>> items,
    String? couponCode,
  }) async {
    state = OrderPlacementState(status: OrderPlacementStatus.loading);

    try {
      // FIRST: Sync the local flutter cart with the server exactly as specified!
      await _syncCartWithBackend(items);

      print('--- PLACING REAL ORDER ---');

      // We do NOT send "items" here. The backend uses the active cart we just synced.
      final Map<String, dynamic> orderPayload = {
        "shippingAddressId": addressId, // <--- FIXED: Now matches the backend DTO
        "shippingMethodId": shippingMethodId,
        "couponCode": couponCode,
      };

      final idempotencyKey = _generateSecureUuid();
      print('Generated Idempotency-Key: $idempotencyKey');

      // Temporarily inject the header for this request
      apiClient.dio.options.headers['Idempotency-Key'] = idempotencyKey;

      final response = await apiClient.post('checkout/start', data: orderPayload);

      print('--- ORDER PLACEMENT SUCCESS ---');
      print('Response: ${response.data}');

      String newOrderNumber = 'SUCCESS';
      if (response.data is Map<String, dynamic> && response.data.containsKey('orderNumber')) {
        newOrderNumber = response.data['orderNumber'];
      }

      state = OrderPlacementState(
        status: OrderPlacementStatus.success,
        createdOrderNumber: newOrderNumber,
      );
      return true;

    } catch (e) {
      print('--- ORDER PLACEMENT FAILED ---');
      print('Error details: $e');

      state = OrderPlacementState(
        status: OrderPlacementStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    } finally {
      // ALWAYS clean up the header
      apiClient.dio.options.headers.remove('Idempotency-Key');
    }
  }

  void reset() {
    state = OrderPlacementState();
  }
}

final orderPlacementProvider = StateNotifierProvider<OrderPlacementNotifier, OrderPlacementState>((ref) {
  return OrderPlacementNotifier();
});

// =====================================================================
// 3. RETURNS & REFUNDS STATE MANAGEMENT
// =====================================================================

enum ReturnStatus { idle, loading, success, error }

class ReturnRequestState {
  final ReturnStatus status;
  final String? errorMessage;

  ReturnRequestState({
    this.status = ReturnStatus.idle,
    this.errorMessage,
  });
}

class ReturnRequestNotifier extends StateNotifier<ReturnRequestState> {
  ReturnRequestNotifier() : super(ReturnRequestState());

  Future<bool> submitReturnRequest({
    required String orderId,
    required String reason,
    required String notes,
    required List<Map<String, dynamic>> items, // e.g., [{"orderItemId": "...", "quantity": 1}]
  }) async {
    state = ReturnRequestState(status: ReturnStatus.loading);

    try {
      print('--- SUBMITTING REAL RETURN REQUEST TO BACKEND ---');

      // Make the real API call instead of the fake delay
      // Note: Assuming your backend route looks like POST /api/orders/{id}/return
      final response = await apiClient.post(
        'orders/$orderId/return',
        data: {
          "reason": reason,
          "notes": notes,
          "items": items,
        },
      );

      print('--- RETURN REQUEST SUCCESS ---');
      print('Response: ${response.data}');

      state = ReturnRequestState(status: ReturnStatus.success);
      return true;

    } catch (e) {
      print('--- RETURN REQUEST FAILED ---');
      print('Error details: $e');

      // Uses the friendly network timeout messages we built earlier!
      String errorMsg = e.toString();
      if (e is DioException && e.error != null) {
        errorMsg = e.error.toString();
      }

      state = ReturnRequestState(
        status: ReturnStatus.error,
        errorMessage: errorMsg,
      );
      return false;
    }
  }

  void reset() {
    state = ReturnRequestState();
  }
}

final returnRequestProvider = StateNotifierProvider<ReturnRequestNotifier, ReturnRequestState>((ref) {
  return ReturnRequestNotifier();
});