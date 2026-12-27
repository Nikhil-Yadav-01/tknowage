import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../../books/domain/models/razorpay_payment_result.dart';
import '../../domain/repositories/razorpay_gateway_service.dart';

/// Normalizes `razorpay_flutter` error messages so Android cancel callbacks
/// (which often pass literal `"undefined"`) display clean user-facing text.
@visibleForTesting
String normalizeRazorpayFailureMessage({
  required int? code,
  required String? rawMessage,
}) {
  final cleaned = rawMessage?.trim() ?? '';
  final lower = cleaned.toLowerCase();
  final isInvalidPlaceholder = cleaned.isEmpty ||
      lower == 'undefined' ||
      lower == 'null' ||
      lower == '{}' ||
      lower == 'error';

  if (code == Razorpay.PAYMENT_CANCELLED) {
    return isInvalidPlaceholder ? 'Payment cancelled.' : cleaned;
  }
  return isInvalidPlaceholder ? 'Payment cancelled or failed.' : cleaned;
}

/// Native Android / iOS Razorpay Checkout SDK launcher via `razorpay_flutter`.
class MobileRazorpayGateway implements RazorpayGatewayService {
  const MobileRazorpayGateway();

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
    final isMobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!isMobile) {
      return const RazorpayPaymentResult.failure(
        'Online Razorpay checkout requires Android, iOS, or Web. Please choose Cash on Delivery on desktop.',
      );
    }

    if (keyId.trim().isEmpty) {
      return const RazorpayPaymentResult.failure(
        'Razorpay public key is not configured for online payments.',
      );
    }

    final completer = Completer<RazorpayPaymentResult>();
    final razorpay = Razorpay();

    void completeOnce(RazorpayPaymentResult result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
      razorpay.clear();
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse res) {
      completeOnce(
        RazorpayPaymentResult(
          success: true,
          razorpayOrderId: res.orderId ?? orderId,
          razorpayPaymentId: res.paymentId,
          razorpaySignature: res.signature,
        ),
      );
    });

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse res) {
      completeOnce(
        RazorpayPaymentResult.failure(
          normalizeRazorpayFailureMessage(
            code: res.code,
            rawMessage: res.message,
          ),
        ),
      );
    });

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse res) {
      completeOnce(
        RazorpayPaymentResult.failure(
          'External wallet selected (${res.walletName ?? 'Wallet'}).',
        ),
      );
    });

    final options = <String, dynamic>{
      'key': keyId.trim(),
      'amount': amountInSubunits,
      'currency': currency,
      'order_id': orderId,
      'name': businessName,
      'description': description,
      'prefill': {
        if (customerName != null && customerName.trim().isNotEmpty)
          'name': customerName.trim(),
        if (customerEmail != null && customerEmail.trim().isNotEmpty)
          'email': customerEmail.trim(),
        if (customerPhone != null && customerPhone.trim().isNotEmpty)
          'contact': customerPhone.trim(),
      },
      'retry': {'enabled': true, 'max_count': 1},
      'modal': {
        'backdropclose': false,
        'escape': false,
        'confirm_close': true,
      },
    };

    try {
      razorpay.open(options);
    } catch (error) {
      completeOnce(
        RazorpayPaymentResult.failure('Failed to open Razorpay checkout: $error'),
      );
    }

    return completer.future;
  }
}

RazorpayGatewayService createPlatformRazorpayGateway() =>
    const MobileRazorpayGateway();
