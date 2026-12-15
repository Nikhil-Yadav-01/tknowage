/// Server-issued Razorpay order session returned by `CreateRazorpayOrder`.
class RazorpayOrderSession {
  final String orderNo;
  final String razorpayOrderId;
  final int amountInSubunits;
  final String currency;
  final String? keyId;

  const RazorpayOrderSession({
    required this.orderNo,
    required this.razorpayOrderId,
    required this.amountInSubunits,
    this.currency = 'INR',
    this.keyId,
  });
}

/// Abstract contract for Razorpay payment operations.
/// In production, calls backend POST /api/Order/Order/CreateRazorpayOrder,
/// VerifyRazorpayPayment, and UpdatePaymentStatus.
abstract class RazorpayRepository {
  Future<RazorpayOrderSession> createRazorpayOrderSession({
    required String orderNo,
    required double amount,
  });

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

  Future<void> updatePaymentStatus({
    required String orderNo,
    required bool isSuccess,
    String? gatewayTxnId,
  });
}
