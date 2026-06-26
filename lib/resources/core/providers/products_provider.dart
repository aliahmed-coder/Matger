// lib/resources/core/providers/products_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../api/network/api_client.dart';
import '../api/models/product_model.dart';

// 1. The Catalog Provider
final productsCatalogProvider = FutureProvider<List<ProductModel>>((ref) async {
  try {
    final response = await apiClient.get('products');

    if (response.statusCode == 200 && response.data != null) {
      final List dataList = (response.data is List)
          ? response.data
          : (response.data['items'] ?? []);

      return dataList.map((json) => ProductModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load store products.');
    }
  } on DioException catch (e) {
    throw Exception(e.response?.data?['message'] ?? 'Unable to connect to the store catalog.');
  } catch (e) {
    throw Exception('An unexpected catalog sync error occurred.');
  }
});

// 2. NEW: Individual Product Details Fetcher Provider
final productDetailsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, productId) async {
  try {
    final response = await apiClient.get('products/$productId');
    if (response.statusCode == 200 && response.data != null) {
      return response.data as Map<String, dynamic>;
    }
    throw Exception('Failed to retrieve product details.');
  } on DioException catch (e) {
    throw Exception(e.response?.data?['message'] ?? 'Unable to load product.');
  } catch (e) {
    throw Exception('An unexpected product detail fetch error occurred.');
  }
});

// 3. The Dynamic Categories Provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  try {
    final response = await apiClient.get('categories');

    if (response.statusCode == 200 && response.data != null) {
      final List<dynamic> data = response.data;

      final List<String> categories = data.map((c) {
        if (c is Map) return c['name']?.toString() ?? '';
        return c.toString();
      }).where((name) => name.isNotEmpty).toList();

      return ['All', ...categories];
    }
  } catch (e) {
    print('Failed to load categories from backend: $e');
  }

  return ['All', 'Shoes', 'Apparel', 'Accessories', 'Electronics'];
});