import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../auth/domain/policies/verification_policy.dart';
import '../../../auth/presentation/providers/auth_session_provider.dart';
import '../../../orders/data/repositories/orders_repository_provider.dart';
import '../../../orders/presentation/providers/orders_controller.dart';
import '../../../rentals/data/repositories/rentals_repository_provider.dart';
import '../../../wallet/data/repositories/razorpay_repository_provider.dart';
import '../../../wallet/domain/repositories/razorpay_gateway_service.dart';
import '../../../wallet/domain/repositories/razorpay_repository.dart';
import '../../data/repositories/cart_repository_provider.dart';
import '../../data/repositories/checkout_repository_provider.dart';
import '../../domain/models/checkout_coupon.dart';
import '../../domain/models/checkout_order.dart';
import '../../domain/models/checkout_preview_summary.dart';
import 'cart_controller.dart';

/// Fetches active promotional coupons for checkout (`GET /api/Coupon`).
final availableCouponsProvider =
    FutureProvider.autoDispose<List<CheckoutCoupon>>((ref) async {
  return ref.watch(checkoutRepositoryProvider).getAvailableCoupons();
});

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

  /// Fetches live server checkout summary for the selected [addressId].
  Future<CheckoutPreviewSummary> getCheckoutPreview({
    required String addressId,
  }) {
    return ref.read(checkoutRepositoryProvider).getCheckoutPreview(
          addressId: addressId,
        );
  }

  /// Validates and applies a coupon code (`POST /api/Coupon/apply-coupon`).
  Future<AppliedCouponResult> applyCoupon({
    required String couponCode,
    required double orderTotal,
  }) {
    return ref.read(checkoutRepositoryProvider).applyCoupon(
          couponCode: couponCode,
          orderTotal: orderTotal,
        );
  }

  /// Creates the server order (`POST /api/Order/Order/Create`), runs
  /// Razorpay SDK + verification when `paymentModeId == 1`, and refreshes state.
  Future<CheckoutOrder> submitFullCheckout({
    required String bookTitle,
    required double payableTotal,
    required bool isRental,
    required String fullName,
    required String mobile,
    required String deliveryAddress,
    required String? addressId,
    required int paymentModeId,
    String? couponCode,
    double discountAmount = 0.0,
    String? remarks,
  }) async {
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canCheckout(authUser, isRental: isRental)) {
      final failure = ValidationFailure(
        VerificationPolicy.restrictionMessageFor(
          authUser,
          actionLabel: isRental ? 'rent a book' : 'complete checkout',
        ),
      );
      state = AsyncError(failure, StackTrace.current);
      throw failure;
    }

    final keepAliveLink = ref.keepAlive();
    state = const AsyncLoading();
    try {
      final checkoutRepo = ref.read(checkoutRepositoryProvider);
      final createdOrder = await checkoutRepo.placeOrder(
        bookTitle: bookTitle,
        total: payableTotal,
        isRental: isRental,
        fullName: fullName,
        mobile: mobile,
        deliveryAddress: deliveryAddress,
        addressId: addressId,
        paymentModeId: paymentModeId,
        couponCode: couponCode,
        remarks: remarks,
        paymentMethod: paymentModeId == 2 ? 'Cash on Delivery' : 'Razorpay',
      );

      if (paymentModeId == 2) {
        final codOrder = createdOrder.copyWith(
          discountAmount: discountAmount,
          status: 'Confirmed',
        );
        state = AsyncData(codOrder);
        _invalidateAfterOrder();
        return codOrder;
      }

      final razorpayRepo = ref.read(razorpayRepositoryProvider);
      final gateway = ref.read(razorpayGatewayProvider);

      final rzpSession = await razorpayRepo.createRazorpayOrderSession(
        orderNo: createdOrder.orderId,
        amount: createdOrder.total,
      );

      final keyId = (rzpSession.keyId != null && rzpSession.keyId!.isNotEmpty)
          ? rzpSession.keyId!
          : RazorpayGatewayService.envRazorpayKeyId;

      final payResult = await gateway.openCheckout(
        keyId: keyId,
        orderId: rzpSession.razorpayOrderId,
        amountInSubunits: rzpSession.amountInSubunits,
        currency: rzpSession.currency,
        businessName: 'TKNOWAGE',
        description: bookTitle,
        customerName: fullName,
        customerEmail: authUser?.email,
        customerPhone: mobile,
      );

      if (!payResult.success) {
        final err = ValidationFailure(
          payResult.errorMessage ??
              'Payment cancelled. Order was not completed.',
        );
        state = AsyncError(err, StackTrace.current);
        throw err;
      }

      final rzpOrderId =
          (payResult.razorpayOrderId ?? rzpSession.razorpayOrderId).trim();
      final rzpPaymentId = (payResult.razorpayPaymentId ?? '').trim();
      final rzpSignature = (payResult.razorpaySignature ?? '').trim();
      if (rzpOrderId.isEmpty || rzpPaymentId.isEmpty || rzpSignature.isEmpty) {
        AppLogger.warning(
          'Missing Razorpay verification fields for ${createdOrder.orderId}',
          tag: 'PAYMENT',
        );
        const err = ServerFailure(
          'Incomplete payment details returned by Razorpay. Please check My Orders before retrying.',
          400,
        );
        state = AsyncError(err, StackTrace.current);
        throw err;
      }

      final verified = await _verifyPaymentWithRetry(
        razorpayRepo: razorpayRepo,
        orderNo: createdOrder.orderId,
        razorpayOrderId: rzpOrderId,
        razorpayPaymentId: rzpPaymentId,
        razorpaySignature: rzpSignature,
      );

      if (!verified) {
        const err = ServerFailure('Payment verification failed.', 400);
        state = AsyncError(err, StackTrace.current);
        throw err;
      }

      final serverStatus = await _fetchServerOrderStatusSafe(
        createdOrder.orderId,
      );
      AppLogger.info(
        'Verified payment $rzpPaymentId for ${createdOrder.orderId} '
        '(serverStatus=${serverStatus ?? 'unavailable'})',
        tag: 'PAYMENT',
      );

      final confirmedOrder = createdOrder.copyWith(
        discountAmount: discountAmount,
        status: serverStatus ?? 'Confirmed',
        paymentId: rzpPaymentId,
        paymentMethod: 'Razorpay',
      );
      state = AsyncData(confirmedOrder);
      _invalidateAfterOrder();
      return confirmedOrder;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    } finally {
      keepAliveLink.close();
    }
  }

  /// Submits the checkout order to the repository and updates state.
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
    final authUser = ref.read(authSessionProvider).user;
    if (!VerificationPolicy.canCheckout(authUser, isRental: isRental)) {
      final failure = ValidationFailure(
        VerificationPolicy.restrictionMessageFor(
          authUser,
          actionLabel: isRental ? 'rent a book' : 'complete checkout',
        ),
      );
      state = AsyncError(failure, StackTrace.current);
      throw failure;
    }

    final keepAliveLink = ref.keepAlive();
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
        addressId: addressId,
        paymentModeId: paymentModeId,
        couponCode: couponCode,
        remarks: remarks,
        paymentMethod: paymentMethod,
        paymentId: paymentId,
      );
      state = AsyncData(order);
      return order;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    } finally {
      keepAliveLink.close();
    }
  }

  Future<bool> _verifyPaymentWithRetry({
    required RazorpayRepository razorpayRepo,
    required String orderNo,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      return await razorpayRepo.verifyRazorpayPayment(
        orderNo: orderNo,
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      );
    } catch (e) {
      final failure = AppFailure.from(e);
      final isTransient = failure is NetworkFailure ||
          (failure is ServerFailure &&
              failure.statusCode != null &&
              failure.statusCode! >= 500);
      if (!isTransient) rethrow;
      AppLogger.warning(
        'Transient error verifying $orderNo (${failure.message}); retrying once.',
        tag: 'PAYMENT',
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return razorpayRepo.verifyRazorpayPayment(
        orderNo: orderNo,
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      );
    }
  }

  /// Reads the authoritative order status from the server after verification.
  /// Never mutates payment status from the client.
  Future<String?> _fetchServerOrderStatusSafe(String orderNo) async {
    try {
      final feed = await ref.read(ordersRepositoryProvider).getMyOrders();
      final target = orderNo.trim().toLowerCase();
      for (final item in feed.orders) {
        if (item.orderNo.trim().toLowerCase() == target) {
          final payStatus = (item.paymentStatus ?? '').trim().toLowerCase();
          final label = item.statusLabel.trim();
          if (payStatus.contains('pending') &&
              !label.toLowerCase().contains('pending')) {
            return 'Pending Payment';
          }
          return label.isNotEmpty ? label : null;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  void _invalidateAfterOrder() {
    ref.invalidate(cartControllerProvider);
    ref.invalidate(cartRepositoryProvider);
    ref.invalidate(ordersControllerProvider);
    ref.invalidate(rentalsRepositoryProvider);
  }

  /// Resets the order submission state.
  void reset() {
    state = const AsyncData(null);
  }
}
