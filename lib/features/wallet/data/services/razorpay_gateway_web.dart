import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import '../../../books/domain/models/razorpay_payment_result.dart';
import '../../domain/repositories/razorpay_gateway_service.dart';

@JS('Razorpay')
extension type _RazorpayJs._(JSObject _) implements JSObject {
  external factory _RazorpayJs(JSObject options);
  external void open();
  external void on(String event, JSFunction handler);
}

@JS('window')
external JSObject get _jsWindow;

/// Flutter Web Razorpay Checkout.js bridge using `dart:js_interop`.
class WebRazorpayGateway implements RazorpayGatewayService {
  const WebRazorpayGateway();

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
    if (!_jsWindow.has('Razorpay')) {
      return const RazorpayPaymentResult.failure(
        'Razorpay Checkout script is not loaded on this page.',
      );
    }

    if (keyId.trim().isEmpty) {
      return const RazorpayPaymentResult.failure(
        'Razorpay public key is not configured for online payments.',
      );
    }

    final completer = Completer<RazorpayPaymentResult>();
    void completeOnce(RazorpayPaymentResult result) {
      if (!completer.isCompleted) {
        completer.complete(result);
      }
    }

    final options = <String, Object?>{
      'key': keyId.trim(),
      'amount': amountInSubunits,
      'currency': currency,
      'order_id': orderId,
      'name': businessName,
      'description': description,
      'prefill': <String, Object?>{
        if (customerName != null && customerName.trim().isNotEmpty)
          'name': customerName.trim(),
        if (customerEmail != null && customerEmail.trim().isNotEmpty)
          'email': customerEmail.trim(),
        if (customerPhone != null && customerPhone.trim().isNotEmpty)
          'contact': customerPhone.trim(),
      },
      'handler': ((JSObject response) {
        final paymentId =
            (response['razorpay_payment_id'] as JSString?)?.toDart;
        final respOrderId =
            (response['razorpay_order_id'] as JSString?)?.toDart;
        final signature =
            (response['razorpay_signature'] as JSString?)?.toDart;
        completeOnce(
          RazorpayPaymentResult(
            success: true,
            razorpayOrderId: respOrderId ?? orderId,
            razorpayPaymentId: paymentId,
            razorpaySignature: signature,
          ),
        );
      }).toJS,
      'modal': <String, Object?>{
        'backdropclose': false,
        'escape': false,
        'confirm_close': true,
        'ondismiss': (() {
          completeOnce(
            const RazorpayPaymentResult.failure('Payment cancelled by user.'),
          );
        }).toJS,
      },
    };

    try {
      final rzp = _RazorpayJs(options.jsify()! as JSObject);
      rzp.on(
        'payment.failed',
        ((JSObject resp) {
          final errorObj = resp['error'];
          String message = 'Payment failed. Please try again.';
          if (errorObj.isA<JSObject>()) {
            final desc =
                ((errorObj as JSObject)['description'] as JSString?)?.toDart;
            if (desc != null && desc.trim().isNotEmpty) {
              message = desc.trim();
            }
          }
          completeOnce(RazorpayPaymentResult.failure(message));
        }).toJS,
      );
      rzp.open();
    } catch (error) {
      completeOnce(
        RazorpayPaymentResult.failure('Unable to launch Razorpay checkout: $error'),
      );
    }

    return completer.future;
  }
}

RazorpayGatewayService createPlatformRazorpayGateway() =>
    const WebRazorpayGateway();
