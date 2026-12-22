import 'package:flutter_test/flutter_test.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:tknowage/features/wallet/data/services/razorpay_gateway_mobile.dart';

void main() {
  group('normalizeRazorpayFailureMessage', () {
    test('replaces literal "undefined" on PAYMENT_CANCELLED', () {
      expect(
        normalizeRazorpayFailureMessage(
          code: Razorpay.PAYMENT_CANCELLED,
          rawMessage: 'undefined',
        ),
        'Payment cancelled.',
      );
    });

    test('handles null/empty on PAYMENT_CANCELLED', () {
      expect(
        normalizeRazorpayFailureMessage(
          code: Razorpay.PAYMENT_CANCELLED,
          rawMessage: null,
        ),
        'Payment cancelled.',
      );
    });

    test('replaces placeholder messages on non-cancel errors', () {
      expect(
        normalizeRazorpayFailureMessage(
          code: Razorpay.NETWORK_ERROR,
          rawMessage: 'undefined',
        ),
        'Payment cancelled or failed.',
      );
      expect(
        normalizeRazorpayFailureMessage(
          code: Razorpay.UNKNOWN_ERROR,
          rawMessage: 'null',
        ),
        'Payment cancelled or failed.',
      );
    });

    test('preserves real gateway error messages', () {
      expect(
        normalizeRazorpayFailureMessage(
          code: Razorpay.UNKNOWN_ERROR,
          rawMessage: 'Bank declined',
        ),
        'Bank declined',
      );
    });
  });
}
