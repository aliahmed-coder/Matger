class CartResponse {
  final String id;
  final double subtotal;
  final double discountAmount;
  final double total;
  final List<CartItemModel> items;

  CartResponse({
    required this.id,
    required this.subtotal,
    required this.discountAmount,
    required this.total,
    required this.items,
  });

  factory CartResponse.fromJson(Map<String, dynamic> json) {
    return CartResponse(
      id: json['id'] ?? '',
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      items: (json['items'] as List?)
          ?.map((item) => CartItemModel.fromJson(item))
          .toList() ?? [],
    );
  }
}

class CartItemModel {
  final String id; // changed from Guid to String
  final String productId;
  final String productName;
  final double unitPrice;
  final int quantity;
  final String? size;
  final String? color;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    this.size,
    this.color,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? '',
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] ?? 1,
      size: json['size'],
      color: json['color'],
    );
  }
}