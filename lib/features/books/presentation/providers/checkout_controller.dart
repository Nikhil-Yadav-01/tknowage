import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/checkout_repository_provider.dart';
import '../../domain/models/checkout_order.dart';

/// Provider for [CheckoutController] managing order placement state and submission lifecycle.
final checkoutControllerProvider =
    AutoDisposeAsyncNotifierProvider<CheckoutController, CheckoutOrder?>(
  CheckoutController.new,
);

class CheckoutController extends AutoDisposeAsyncNotifier<CheckoutOrder?> {
  @override
  FutureOr<CheckoutOrder?> build() {
    return null;
  }

  /// Submits the checkout order to the repository and updates state.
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
    state = const AsyncLoading();
    try {
      final repository = ref.read(checkoutRepositoryProvider);
      final order = await repository.placeOrder(
        bookTitle: bookTitle,
        total: total,
        isRental: isRental,
        fullName: fullName,
        mobile: mobile,
        deliveryAddress: deliveryAddress,
        couponCode: couponCode,
        paymentMethod: paymentMethod,
        paymentId: paymentId,
      );
      state = AsyncData(order);
      return order;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  /// Resets the order submission state.
  void reset() {
    state = const AsyncData(null);
  }
}
