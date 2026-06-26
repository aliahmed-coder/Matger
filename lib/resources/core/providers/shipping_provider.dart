import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../api/network/api_client.dart';
import '../api/models/shipping_method_model.dart'; // Make sure this matches your model file name

// This fetches the REAL shipping methods from the C# database
final shippingMethodsProvider = FutureProvider<List<ShippingMethodModel>>((ref) async {
  try {
    print('--- FETCHING REAL SHIPPING METHODS ---');
    // NOTE: Ask Mohammed if the endpoint is 'shipping-methods' or 'shipping'
    final response = await apiClient.get('shipping-methods');

    if (response.data is List) {
      return (response.data as List).map((e) => ShippingMethodModel.fromJson(e)).toList();
    } else if (response.data is Map<String, dynamic> && response.data.containsKey('items')) {
      return (response.data['items'] as List).map((e) => ShippingMethodModel.fromJson(e)).toList();
    }
    return [];
  } catch (e) {
    print('--- FAILED TO FETCH SHIPPING METHODS ---');
    print(e);
    return [];
  }
});

// State provider to hold the one the user currently selected
final selectedShippingProvider = StateProvider<ShippingMethodModel?>((ref) {
  return null;
});