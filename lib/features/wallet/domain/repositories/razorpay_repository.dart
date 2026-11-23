/// Abstract contract for Razorpay payment operations.
/// In production, calls backend POST /api/Order/Order/CreateRazorpayOrder and VerifyRazorpayPayment.
abstract class RazorpayRepository {
  Future<String> createRazorpayOrder({
    required String orderNo,
    required double amount,
  });

  Future<bool> verifyRazorpayPayment({
    required String orderNo,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
}
