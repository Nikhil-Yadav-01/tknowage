import 'dart:math';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/checkout_coupon.dart';
import '../../domain/models/checkout_order.dart';
import '../../domain/models/checkout_preview_summary.dart';
import '../../domain/repositories/checkout_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Concrete mock implementation of [CheckoutRepository] for offline testing and development preview.
class MockCheckoutRepository implements CheckoutRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;

  MockCheckoutRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
  });

  CheckoutOrder? _lastOrder;

  @override
  Future<CheckoutOrder> placeOrder({
    required String bookTitle,
    required double total,
    required bool isRental,
    required String fullName,
    required String mobile,
    required String deliveryAddress,
    String? addressId,
    int paymentModeId = 1,
    String? couponCode,
    String? remarks,
    String paymentMethod = 'Razorpay',
    String? paymentId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to complete order. Payment gateway timed out. Please try again.',
      );
    }

    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated payment timeout. Tap to retry placing your order.',
        );
      }
    }

    final randomId = 1000 + Random().nextInt(9000);
    final order = CheckoutOrder(
      orderId: 'T9A-$randomId',
      bookTitle: bookTitle,
      total: total,
      isRental: isRental,
      fullName: fullName,
      mobile: mobile,
      deliveryAddress: deliveryAddress,
      addressId: addressId,
      paymentModeId: paymentModeId,
      couponCode: couponCode,
      remarks: remarks,
      status: 'Confirmed',
      placedAt: DateTime.now(),
      paymentId: paymentId ?? 'pay_sim_${DateTime.now().millisecondsSinceEpoch}',
      paymentMethod: paymentModeId == 2 ? 'Cash on Delivery' : paymentMethod,
    );

    _lastOrder = order;
    return order;
  }

  @override
  Future<CheckoutPreviewSummary> getCheckoutPreview({
    required String addressId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Unable to load checkout summary.');
    }
    return const CheckoutPreviewSummary(
      subTotal: 0,
      grandTotal: 0,
      isFreeDelivery: true,
    );
  }

  @override
  Future<List<CheckoutCoupon>> getAvailableCoupons() async => const [
        CheckoutCoupon(
          id: 1,
          code: 'WELCOME20',
          title: 'Welcome 20% Off',
          description: 'Get 20% off on orders above ₹500',
          discountType: 'PERCENTAGE',
          discountValue: 20,
          minOrderAmount: 500,
          maxDiscount: 200,
        ),
        CheckoutCoupon(
          id: 2,
          code: 'KARMA100',
          title: 'Flat ₹100 Off',
          description: 'Flat ₹100 off above ₹150',
          discountType: 'flat',
          discountValue: 100,
          minOrderAmount: 150,
          maxDiscount: 100,
        ),
      ];

  @override
  Future<AppliedCouponResult> applyCoupon({
    required String couponCode,
    required double orderTotal,
  }) async {
    final normalized = couponCode.trim().toUpperCase();
    final coupons = await getAvailableCoupons();
    for (final c in coupons) {
      if (c.code == normalized) {
        final discount = c.computeDiscount(orderTotal);
        return AppliedCouponResult(
          couponCode: normalized,
          discountAmount: discount,
          finalTotal: (orderTotal - discount).clamp(0.0, double.infinity),
          message: 'Coupon applied successfully',
        );
      }
    }
    throw const ValidationFailure('Invalid coupon code.');
  }

  @override
  Future<String> createRazorpayOrder(String orderNo) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to generate Razorpay order.');
    }
    return 'rzp_order_mock_${DateTime.now().millisecondsSinceEpoch}';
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
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Payment signature verification failed.');
    }
    return true;
  }

  @override
  Future<CheckoutOrder?> getLastOrder() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to retrieve order history.');
    }

    return _lastOrder;
  }
}
