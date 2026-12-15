/// Domain model for an available checkout promo coupon from `GET /api/Coupon`.
class CheckoutCoupon {
  final int? id;
  final String code;
  final String title;
  final String description;
  final String discountType;
  final double discountValue;
  final double minOrderAmount;
  final double maxDiscount;
  final DateTime? expiryDate;

  const CheckoutCoupon({
    this.id,
    required this.code,
    this.title = '',
    this.description = '',
    this.discountType = 'flat',
    required this.discountValue,
    this.minOrderAmount = 0.0,
    this.maxDiscount = 0.0,
    this.expiryDate,
  });

  bool get isPercentage => discountType.toLowerCase().contains('percent');

  bool isExpired(DateTime now) =>
      expiryDate != null && !expiryDate!.isAfter(now);

  String get formattedBadge {
    if (isPercentage) {
      return '${discountValue.toInt()}% OFF';
    }
    return '₹${discountValue.toInt()} OFF';
  }

  /// Calculates preview discount for [subtotal], returning `0` when below
  /// `minOrderAmount`.
  double computeDiscount(double subtotal) {
    if (subtotal <= 0 || subtotal < minOrderAmount) return 0.0;
    double rawDiscount =
        isPercentage ? (subtotal * discountValue / 100.0) : discountValue;
    if (maxDiscount > 0 && rawDiscount > maxDiscount) {
      rawDiscount = maxDiscount;
    }
    if (rawDiscount > subtotal) {
      rawDiscount = subtotal;
    }
    return rawDiscount < 0 ? 0.0 : rawDiscount;
  }
}

/// Result returned when applying a promo coupon at checkout.
class AppliedCouponResult {
  final String couponCode;
  final double discountAmount;
  final double? finalTotal;
  final String? message;

  const AppliedCouponResult({
    required this.couponCode,
    required this.discountAmount,
    this.finalTotal,
    this.message,
  });
}
