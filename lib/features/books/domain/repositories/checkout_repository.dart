import '../models/checkout_coupon.dart';
import '../models/checkout_order.dart';
import '../models/checkout_preview_summary.dart';

abstract class CheckoutRepository {
  /// Places an order with user details, saved [addressId] (UUID),
  /// [paymentModeId] (`1` = Razorpay Online, `2` = Cash on Delivery), and payment total.
  Future<CheckoutOrder> placeOrder({
    required String bookTitle,
    required double total,
    required bool isRental,
    required String fullName,
    required String mobile,
    required String deliveryAddress,
    String? addressId,
    int paymentModeId = 1,
    String? couponCode,
    String? remarks,
    String paymentMethod = 'Razorpay',
    String? paymentId,
  });

  /// Fetches the server-calculated checkout summary (delivery, fees, GST,
  /// security deposit, grand total) for [addressId].
  Future<CheckoutPreviewSummary> getCheckoutPreview({
    required String addressId,
  });

  /// Fetches available promotional coupons from `/api/Coupon`.
  Future<List<CheckoutCoupon>> getAvailableCoupons();

  /// Applies/validates a promo [couponCode] via `/api/Coupon/apply-coupon`.
  Future<AppliedCouponResult> applyCoupon({
    required String couponCode,
    required double orderTotal,
  });

  /// Initiates a Razorpay order from backend
  Future<String> createRazorpayOrder(String orderNo);

  /// Verifies a Razorpay payment signature
  Future<bool> verifyRazorpayPayment({
    required String orderNo,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  /// Retrieves the most recently placed order, if any.
  Future<CheckoutOrder?> getLastOrder();
}
