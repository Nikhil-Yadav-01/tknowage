import '../../domain/repositories/razorpay_repository.dart';

/// Simulated mock implementation of Razorpay payments for offline/unit tests.
class FakeRazorpayRepository implements RazorpayRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateFailure;

  const FakeRazorpayRepository({
    this.simulatedDelay = const Duration(milliseconds: 200),
    this.shouldSimulateFailure = false,
  });

  @override
  Future<RazorpayOrderSession> createRazorpayOrderSession({
    required String orderNo,
    required double amount,
  }) async {
    final rzpId = await createRazorpayOrder(orderNo: orderNo, amount: amount);
    return RazorpayOrderSession(
      orderNo: orderNo,
      razorpayOrderId: rzpId,
      amountInSubunits: (amount * 100).round(),
      keyId: 'rzp_test_mock_key',
    );
  }

  @override
  Future<String> createRazorpayOrder({
    required String orderNo,
    required double amount,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateFailure) {
      throw Exception('Payment gateway initialization failed');
    }
    return 'order_fake_${DateTime.now().millisecondsSinceEpoch}';
  }

  @override
  Future<bool> verifyRazorpayPayment({
    required String orderNo,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateFailure) {
      return false;
    }
    return true;
  }

  @override
  Future<void> updatePaymentStatus({
    required String orderNo,
    required bool isSuccess,
    String? gatewayTxnId,
  }) async {}
}
