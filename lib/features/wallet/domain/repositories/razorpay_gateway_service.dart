import '../../../books/domain/models/razorpay_payment_result.dart';

/// Platform abstraction for launching the live Razorpay Checkout UI
/// (`razorpay_flutter` SDK on Android/iOS, Checkout.js interop on Web).
abstract class RazorpayGatewayService {
  /// Default public Key ID override configured via `--dart-define=RAZORPAY_KEY_ID=...`.
  static const String envRazorpayKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );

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
  });
}
