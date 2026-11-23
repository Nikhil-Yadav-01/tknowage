import '../models/checkout_order.dart';

abstract class CheckoutRepository {
  /// Places an order with user details, shipping address, and payment total.
  Future<CheckoutOrder> placeOrder({
    required String bookTitle,
    required double total,
    required bool isRental,
    required String fullName,
    required String mobile,
    required String deliveryAddress,
    String? couponCode,
    String paymentMethod = 'Razorpay',
    String? paymentId,
  });

  /// Simulates initiating a Razorpay order from backend
  Future<String> createRazorpayOrder(String orderNo);

  /// Simulates verifying a Razorpay payment signature
  Future<bool> verifyRazorpayPayment({
    required String orderNo,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });

  /// Retrieves the most recently placed order, if any.
  Future<CheckoutOrder?> getLastOrder();
}
