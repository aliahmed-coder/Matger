class ProductReviewModel {
  final String id;
  final String userFullName;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  ProductReviewModel({
    required this.id,
    required this.userFullName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      id: json['id'] ?? '',
      userFullName: json['userFullName'] ?? 'Anonymous',
      rating: json['rating'] ?? 5,
      comment: json['comment'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}