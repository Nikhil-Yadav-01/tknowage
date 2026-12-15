import '../../../books/domain/models/razorpay_payment_result.dart';
import '../../domain/repositories/razorpay_gateway_service.dart';

class _UnsupportedRazorpayGateway implements RazorpayGatewayService {
  const _UnsupportedRazorpayGateway();

  @override
  Future<RazorpayPaymentResult> openCheckout({
    required String keyId,
    required String orderId,
    required int amountInSubunits,
    required String currency,
    required String businessName,
    required String description,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
  }) async {
    return const RazorpayPaymentResult.failure(
      'Online Razorpay checkout is not supported on this platform. Please use Cash on Delivery.',
    );
  }
}

RazorpayGatewayService createPlatformRazorpayGateway() =>
    const _UnsupportedRazorpayGateway();
