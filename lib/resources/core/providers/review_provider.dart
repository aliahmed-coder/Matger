import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:dio/dio.dart';
import '../api/models/review_model.dart';
import '../api/network/api_client.dart';

class ProductReviewsNotifier extends StateNotifier<AsyncValue<List<ProductReviewModel>>> {
  final Ref ref;
  final String productId;

  ProductReviewsNotifier({required this.ref, required this.productId}) : super(const AsyncLoading()) {
    fetchReviews();
  }

  // --- READ (Fetch Live Reviews From Backend) ---
  Future<void> fetchReviews() async {
    try {
      // FIXED: Removed 'api/' because your apiClient already includes it in baseUrl
      final response = await apiClient.get('products/$productId/reviews');

      if (!mounted) return;

      if (response.statusCode == 200 && response.data != null) {
        final dynamic responseData = response.data;
        List<dynamic> items = [];

        // Safely extract the list depending on how the backend wraps it
        if (responseData is List) {
          items = responseData;
        } else if (responseData is Map && responseData['items'] != null) {
          items = responseData['items'];
        } else if (responseData is Map && responseData['data'] != null) {
          items = responseData['data'];
        }

        final reviews = items.map((e) => ProductReviewModel.fromJson(e)).toList();
        state = AsyncValue.data(reviews);
      } else {
        state = AsyncValue.error('Failed to parse reviews from server.', StackTrace.current);
      }
    } catch (e, stack) {
      print('Backend error fetching reviews: $e');
      if (mounted) {
        state = AsyncValue.error(e, stack);
      }
    }
  }

  // --- CREATE (Post New Review to Backend) ---
  Future<String?> addReview(int rating, String comment) async {
    try {
      // FIXED: Removed 'api/' to keep url mapping clean and prevent 404 errors
      final response = await apiClient.post(
        'products/$productId/reviews',
        data: {
          'rating': rating,
          'comment': comment,
        },
      );

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        // Re-fetch all reviews from the server so the list immediately updates
        await fetchReviews();
        return null; // Success!
      }
      return 'Failed to save your review to the server.';

    } on DioException catch (e) {
      print('Backend error adding review: ${e.message}');
      if (e.response?.data != null && e.response?.data is Map) {
        return e.response?.data['message'] ?? 'Failed to submit review.';
      }
      return 'Network error: completely unable to reach the review database.';
    } catch (e) {
      print('Unexpected review exception: $e');
      return 'An unexpected error occurred while saving your review.';
    }
  }
}

// Global provider using a family identifier
final productReviewsProvider = StateNotifierProvider.family<
    ProductReviewsNotifier,
    AsyncValue<List<ProductReviewModel>>,
    String
>((ref, productId) {
  return ProductReviewsNotifier(ref: ref, productId: productId);
});