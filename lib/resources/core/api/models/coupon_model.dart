class CouponModel {
  final String code;
  final double discountValue; // Can be a flat rate (e.g., $10) or percentage (e.g., 15%)
  final bool isPercentage;

  CouponModel({
    required this.code,
    required this.discountValue,
    required this.isPercentage,
  });

  // Helper method to compute how much money is saved
  double calculateDiscountAmount(double subtotal) {
    if (isPercentage) {
      return subtotal * (discountValue / 100);
    }
    return discountValue;
  }
}