import 'dart:math';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/checkout_order.dart';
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
    String? couponCode,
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
      status: 'Confirmed',
      placedAt: DateTime.now(),
      paymentId: paymentId ?? 'pay_sim_${DateTime.now().millisecondsSinceEpoch}',
      paymentMethod: paymentMethod,
    );

    _lastOrder = order;
    return order;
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
