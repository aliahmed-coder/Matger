// lib/resources/core/api/models/product_model.dart

class ProductModel {
  final String id;
  final String name;
  final double price;
  final double rating;
  final String category;
  final String imageUrl;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.rating = 0.0,
    required this.category,
    required this.imageUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unnamed Product',

      // Matches your backend ProductResponse.cs (EffectivePrice or Price)
      price: (json['effectivePrice'] as num?)?.toDouble() ??
          (json['price'] as num?)?.toDouble() ?? 0.0,

      rating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,

      // FIXED: Maps to the backend's 'categoryName'
      category: json['categoryName']?.toString() ??
          json['category']?.toString() ?? 'General',

      imageUrl: _extractFirstImage(json),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'rating': rating,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  // Safely grab the first image from the backend's Images array
  static String _extractFirstImage(Map<String, dynamic> json) {
    if (json['images'] != null && json['images'] is List && (json['images'] as List).isNotEmpty) {
      final firstImage = (json['images'] as List)[0];
      if (firstImage is Map) {
        return firstImage['url']?.toString() ?? '';
      }
    }
    return json['imageUrl']?.toString() ?? '';
  }
}