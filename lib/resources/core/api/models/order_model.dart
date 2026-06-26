class OrderModel {
  final String id;
  final String orderNumber;
  final String status;
  final double subtotal;
  final double discountAmount;
  final double shippingFee;
  final double total;
  final String? couponCode;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.subtotal,
    required this.discountAmount,
    required this.shippingFee,
    required this.total,
    this.couponCode,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? '',
      orderNumber: json['orderNumber'] ?? '',
      status: json['status'] ?? 'Pending',
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      shippingFee: (json['shippingFee'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      couponCode: json['couponCode'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      items: (json['items'] as List? ?? [])
          .map((item) => OrderItemModel.fromJson(item))
          .toList(),
    );
  }
}

class OrderItemModel {
  final String id;
  final String productId;
  final String productName;
  final String? variantName;
  final double unitPrice;
  final int quantity;
  final double total;

  OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.variantName,
    required this.unitPrice,
    required this.quantity,
    required this.total,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] ?? '',
      productId: json['productId'] ?? '',
      productName: json['productNameSnapshot'] ?? 'Unknown Product',
      variantName: json['variantNameSnapshot'],
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] ?? 1,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
    );
  }
}