/// Result of a Razorpay payment gateway simulation or transaction.
class RazorpayPaymentResult {
  final bool success;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? razorpaySignature;
  final String? errorMessage;

  const RazorpayPaymentResult({
    required this.success,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.razorpaySignature,
    this.errorMessage,
  });

  const RazorpayPaymentResult.failure([
    this.errorMessage = 'Payment was cancelled or failed',
  ])  : success = false,
        razorpayOrderId = null,
        razorpayPaymentId = null,
        razorpaySignature = null;
}
