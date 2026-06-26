class ShippingMethodModel {
  final String id;
  final String name;
  final String code;
  final double baseCost;
  final int estimatedDeliveryDays;

  ShippingMethodModel({
    required this.id,
    required this.name,
    required this.code,
    required this.baseCost,
    required this.estimatedDeliveryDays,
  });

  factory ShippingMethodModel.fromJson(Map<String, dynamic> json) {
    return ShippingMethodModel(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Unknown Shipping',
      code: json['code'] ?? '',
      baseCost: (json['baseCost'] as num?)?.toDouble() ?? 0.0,
      estimatedDeliveryDays: json['estimatedDeliveryDays'] ?? 3,
    );
  }
}