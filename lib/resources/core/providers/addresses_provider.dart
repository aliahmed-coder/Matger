import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../api/network/api_client.dart';
import '../api/models/address_model.dart';

// This fetches and manages the REAL addresses linked to the logged-in user
class CustomerAddressesNotifier extends AsyncNotifier<List<CustomerAddressModel>> {
  @override
  Future<List<CustomerAddressModel>> build() async {
    return _fetchAddressesFromBackend();
  }

  // --- 1. FETCH ADDRESSES ---
  Future<List<CustomerAddressModel>> _fetchAddressesFromBackend() async {
    try {
      print('--- FETCHING REAL USER ADDRESSES ---');
      final response = await apiClient.get('addresses');

      if (response.data is List) {
        return (response.data as List).map((e) => CustomerAddressModel.fromMap(e)).toList();
      } else if (response.data is Map<String, dynamic> && response.data.containsKey('items')) {
        return (response.data['items'] as List).map((e) => CustomerAddressModel.fromMap(e)).toList();
      }
      return [];
    } catch (e) {
      print('--- FAILED TO FETCH ADDRESSES ---');
      print(e);
      return [];
    }
  }

  // --- 2. ADD ADDRESS ---
  Future<void> addAddress(CustomerAddressModel newAddress) async {
    try {
      // 🌟 FIXED: Used the model's clean map method which includes floor, apartment, postalCode, and notes!
      final payload = newAddress.toCreateRequestMap();

      await apiClient.post('addresses', data: payload);

      // Refresh the list after successful add
      state = await AsyncValue.guard(() => _fetchAddressesFromBackend());
    } catch (e) {
      print('--- FAILED TO ADD ADDRESS ---');
      print(e);
    }
  }

  // --- 3. UPDATE ADDRESS ---
  Future<void> updateAddress(CustomerAddressModel updatedAddress) async {
    try {
      // 🌟 FIXED: Used the model's clean map method here as well so all updates are passed down
      final payload = updatedAddress.toCreateRequestMap();

      // FIXED: Changed .put to .patch so the backend accepts it!
      await apiClient.patch('addresses/${updatedAddress.id}', data: payload);

      // Refresh the list after successful update
      state = await AsyncValue.guard(() => _fetchAddressesFromBackend());
    } catch (e) {
      print('--- FAILED TO UPDATE ADDRESS ---');
      print(e);
    }
  }

  // --- 4. DELETE ADDRESS ---
  Future<void> deleteAddress(String id) async {
    try {
      // Optimistically remove it from UI instantly
      if (state.hasValue) {
        state = AsyncValue.data(state.value!.where((addr) => addr.id != id).toList());
      }

      await apiClient.delete('addresses/$id');

      // Verify with backend
      state = await AsyncValue.guard(() => _fetchAddressesFromBackend());
    } catch (e) {
      print('--- FAILED TO DELETE ADDRESS ---');
      print(e);
    }
  }
}

final customerAddressesProvider = AsyncNotifierProvider<CustomerAddressesNotifier, List<CustomerAddressModel>>(
      () => CustomerAddressesNotifier(),
);

// State provider to hold the specific address the user clicked on during checkout
final selectedCheckoutAddressProvider = StateProvider<CustomerAddressModel?>((ref) {
  return null;
});