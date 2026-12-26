import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/books/data/repositories/checkout_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_checkout_repository.dart';
import 'package:tknowage/features/books/domain/models/checkout_order.dart';
import 'package:tknowage/features/books/domain/models/razorpay_payment_result.dart';
import 'package:tknowage/features/books/presentation/providers/checkout_controller.dart';
import 'package:tknowage/features/orders/data/repositories/orders_repository_provider.dart';
import 'package:tknowage/features/orders/domain/models/user_order.dart';
import 'package:tknowage/features/orders/domain/repositories/orders_repository.dart';
import 'package:tknowage/features/orders/presentation/providers/orders_controller.dart';
import 'package:tknowage/features/wallet/data/repositories/fake_razorpay_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/razorpay_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/repositories/razorpay_gateway_service.dart';
import 'package:tknowage/features/wallet/domain/repositories/razorpay_repository.dart';

class _TestVerifiedSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_verified',
          name: 'Verified Tester',
          email: 'verified@example.com',
          phoneNumber: '9876543210',
          token: 'jwt_verified',
          isPhoneVerified: true,
          isKycVerified: true,
        ),
        isGuest: false,
      );
}

void main() {
  group('CheckoutController Tests', () {
    test('initial state is null', () {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final state = container.read(checkoutControllerProvider);
      expect(state.value, isNull);
    });

    test('placeOrder successfully creates order and updates state', () async {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);
      final order = await notifier.placeOrder(
        bookTitle: 'Atomic Habits',
        total: 105.0,
        isRental: true,
        fullName: 'Jane Doe',
        mobile: '9876543210',
        deliveryAddress: '123 Baker St',
      );

      expect(order.bookTitle, 'Atomic Habits');
      final state = container.read(checkoutControllerProvider);
      expect(state.hasValue, true);
      expect(state.value!.orderId, order.orderId);
    });

    test('reset clears order state back to null', () async {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);
      await notifier.placeOrder(
        bookTitle: 'Atomic Habits',
        total: 105.0,
        isRental: true,
        fullName: 'Jane Doe',
        mobile: '9876543210',
        deliveryAddress: '123 Baker St',
      );

      expect(container.read(checkoutControllerProvider).value, isNotNull);

      notifier.reset();
      expect(container.read(checkoutControllerProvider).value, isNull);
    });

    test('transitions to AsyncError when repository throws', () async {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(
            MockCheckoutRepository(shouldThrow: true),
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);

      expect(
        () => notifier.placeOrder(
          bookTitle: 'Atomic Habits',
          total: 105.0,
          isRental: true,
          fullName: 'Jane Doe',
          mobile: '9876543210',
          deliveryAddress: '123 Baker St',
        ),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('placeOrder throws ValidationFailure for rental when user KYC is pending approval', () async {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestPendingSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);
      expect(
        () => notifier.placeOrder(
          bookTitle: 'Atomic Habits',
          total: 105.0,
          isRental: true,
          fullName: 'Jane Doe',
          mobile: '9876543210',
          deliveryAddress: '123 Baker St',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('placeOrder succeeds for buy order when user KYC is pending approval', () async {
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestPendingSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(checkoutControllerProvider.notifier);
      final order = await notifier.placeOrder(
        bookTitle: 'Atomic Habits',
        total: 299.0,
        isRental: false,
        fullName: 'Jane Doe',
        mobile: '9876543210',
        deliveryAddress: '123 Baker St',
      );

      expect(order.bookTitle, 'Atomic Habits');
      expect(order.isRental, isFalse);
    });

    test('submitFullCheckout completes Cash on Delivery without Razorpay gateway',
        () async {
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult.failure('should not be called'),
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
          razorpayRepositoryProvider.overrideWithValue(
            const FakeRazorpayRepository(simulatedDelay: Duration.zero),
          ),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
        ],
      );
      addTearDown(container.dispose);

      final order = await container
          .read(checkoutControllerProvider.notifier)
          .submitFullCheckout(
            bookTitle: 'Clean Code',
            payableTotal: 299,
            isRental: false,
            fullName: 'Nikhil Yadav',
            mobile: '9455366424',
            deliveryAddress: 'Delhi, 110085',
            addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
            paymentModeId: 2,
          );

      expect(spyGateway.openCalls, 0);
      expect(order.paymentMethod, 'Cash on Delivery');
      expect(order.status, 'Confirmed');
    });

    test('submitFullCheckout launches Razorpay gateway and verifies payment on mode 1',
        () async {
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult(
          success: true,
          razorpayOrderId: 'order_fake_1',
          razorpayPaymentId: 'pay_live_987',
          razorpaySignature: 'sig_live_abc',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
          razorpayRepositoryProvider.overrideWithValue(
            const FakeRazorpayRepository(simulatedDelay: Duration.zero),
          ),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
        ],
      );
      addTearDown(container.dispose);

      final order = await container
          .read(checkoutControllerProvider.notifier)
          .submitFullCheckout(
            bookTitle: 'Clean Code',
            payableTotal: 299,
            isRental: false,
            fullName: 'Nikhil Yadav',
            mobile: '9455366424',
            deliveryAddress: 'Delhi, 110085',
            addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
            paymentModeId: 1,
          );

      expect(spyGateway.openCalls, 1);
      expect(order.paymentId, 'pay_live_987');
      expect(order.paymentMethod, 'Razorpay');
      expect(order.status, 'Confirmed');
    });

    test('submitFullCheckout throws ValidationFailure on gateway cancel/error',
        () async {
      final spyRzpRepo = _SpyRazorpayRepository();
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult.failure('Payment cancelled by user.'),
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
          razorpayRepositoryProvider.overrideWithValue(spyRzpRepo),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(checkoutControllerProvider.notifier).submitFullCheckout(
              bookTitle: 'Clean Code',
              payableTotal: 299,
              isRental: false,
              fullName: 'Nikhil Yadav',
              mobile: '9455366424',
              deliveryAddress: 'Delhi, 110085',
              addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
              paymentModeId: 1,
            ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(spyRzpRepo.updatePaymentStatusCalls, 0);
      expect(spyRzpRepo.verifyCalls, 0);
    });

    test('submitFullCheckout rejects empty Razorpay verification fields without calling verify or updatePaymentStatus',
        () async {
      final spyRzpRepo = _SpyRazorpayRepository();
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult(
          success: true,
          razorpayOrderId: 'order_fake_1',
          razorpayPaymentId: '   ',
          razorpaySignature: '',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
          razorpayRepositoryProvider.overrideWithValue(spyRzpRepo),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(checkoutControllerProvider.notifier).submitFullCheckout(
              bookTitle: 'Clean Code',
              payableTotal: 299,
              isRental: false,
              fullName: 'Nikhil Yadav',
              mobile: '9455366424',
              deliveryAddress: 'Delhi, 110085',
              addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
              paymentModeId: 1,
            ),
        throwsA(isA<ServerFailure>()),
      );
      expect(spyRzpRepo.verifyCalls, 0);
      expect(spyRzpRepo.updatePaymentStatusCalls, 0);
    });

    test('submitFullCheckout retries verifyRazorpayPayment once on transient NetworkFailure and never calls updatePaymentStatus',
        () async {
      final spyRzpRepo = _SpyRazorpayRepository(
        verifyBehavior: (attempt) {
          if (attempt == 1) throw const NetworkFailure('Temporary timeout');
          return true;
        },
      );
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult(
          success: true,
          razorpayOrderId: 'order_fake_1',
          razorpayPaymentId: 'pay_retry_ok',
          razorpaySignature: 'sig_retry_ok',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
          razorpayRepositoryProvider.overrideWithValue(spyRzpRepo),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
          ordersRepositoryProvider.overrideWithValue(_FakeOrdersRepository()),
        ],
      );
      addTearDown(container.dispose);

      final order = await container
          .read(checkoutControllerProvider.notifier)
          .submitFullCheckout(
            bookTitle: 'Clean Code',
            payableTotal: 299,
            isRental: false,
            fullName: 'Nikhil Yadav',
            mobile: '9455366424',
            deliveryAddress: 'Delhi, 110085',
            addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
            paymentModeId: 1,
          );

      expect(spyRzpRepo.verifyCalls, 2);
      expect(spyRzpRepo.updatePaymentStatusCalls, 0);
      expect(order.paymentId, 'pay_retry_ok');
      expect(order.status, 'Confirmed');
    });

    test('submitFullCheckout does not retry 4xx ServerFailure and never calls updatePaymentStatus',
        () async {
      final spyRzpRepo = _SpyRazorpayRepository(
        verifyBehavior: (_) =>
            throw const ServerFailure('Invalid signature', 400),
      );
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult(
          success: true,
          razorpayOrderId: 'order_fake_1',
          razorpayPaymentId: 'pay_bad_sig',
          razorpaySignature: 'sig_bad',
        ),
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(MockCheckoutRepository()),
          razorpayRepositoryProvider.overrideWithValue(spyRzpRepo),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(checkoutControllerProvider.notifier).submitFullCheckout(
              bookTitle: 'Clean Code',
              payableTotal: 299,
              isRental: false,
              fullName: 'Nikhil Yadav',
              mobile: '9455366424',
              deliveryAddress: 'Delhi, 110085',
              addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
              paymentModeId: 1,
            ),
        throwsA(isA<ServerFailure>().having((e) => e.statusCode, 'code', 400)),
      );
      expect(spyRzpRepo.verifyCalls, 1);
      expect(spyRzpRepo.updatePaymentStatusCalls, 0);
    });

    test('submitFullCheckout propagates server Pending Payment status and invalidates ordersControllerProvider',
        () async {
      final spyRzpRepo = _SpyRazorpayRepository();
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult(
          success: true,
          razorpayOrderId: 'order_fake_1',
          razorpayPaymentId: 'pay_pending_1',
          razorpaySignature: 'sig_pending_1',
        ),
      );
      final checkoutRepo = _CapturingCheckoutRepository();
      final ordersRepo = _FakeOrdersRepository(
        matchOrderNo: () => checkoutRepo.lastOrderNo,
        statusLabelBuilder: (_) => 'Pending Payment',
        paymentStatus: 'Pending',
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          razorpayRepositoryProvider.overrideWithValue(spyRzpRepo),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
          ordersRepositoryProvider.overrideWithValue(ordersRepo),
        ],
      );
      addTearDown(container.dispose);

      // Prime ordersControllerProvider so we can confirm invalidation re-fetches.
      final sub = container.listen(ordersControllerProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(ordersControllerProvider.future);
      final callsBefore = ordersRepo.getMyOrdersCalls;

      final order = await container
          .read(checkoutControllerProvider.notifier)
          .submitFullCheckout(
            bookTitle: 'Clean Code',
            payableTotal: 299,
            isRental: false,
            fullName: 'Nikhil Yadav',
            mobile: '9455366424',
            deliveryAddress: 'Delhi, 110085',
            addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
            paymentModeId: 1,
          );

      expect(order.status, 'Pending Payment');
      expect(spyRzpRepo.updatePaymentStatusCalls, 0);
      await container.read(ordersControllerProvider.future);
      expect(ordersRepo.getMyOrdersCalls, greaterThan(callsBefore));
    });

    test('submitFullCheckout marks order Pending Payment when server paymentStatus is Pending even if orderStatus is Placed',
        () async {
      final spyRzpRepo = _SpyRazorpayRepository();
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult(
          success: true,
          razorpayOrderId: 'order_fake_1',
          razorpayPaymentId: 'pay_pending_2',
          razorpaySignature: 'sig_pending_2',
        ),
      );
      final checkoutRepo = _CapturingCheckoutRepository();
      final ordersRepo = _FakeOrdersRepository(
        matchOrderNo: () => checkoutRepo.lastOrderNo,
        statusLabelBuilder: (_) => 'Placed',
        paymentStatus: 'Pending',
      );
      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
          checkoutRepositoryProvider.overrideWithValue(checkoutRepo),
          razorpayRepositoryProvider.overrideWithValue(spyRzpRepo),
          razorpayGatewayProvider.overrideWithValue(spyGateway),
          ordersRepositoryProvider.overrideWithValue(ordersRepo),
        ],
      );
      addTearDown(container.dispose);

      final order = await container
          .read(checkoutControllerProvider.notifier)
          .submitFullCheckout(
            bookTitle: 'Clean Code',
            payableTotal: 299,
            isRental: false,
            fullName: 'Nikhil Yadav',
            mobile: '9455366424',
            deliveryAddress: 'Delhi, 110085',
            addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
            paymentModeId: 1,
          );

      expect(order.status, 'Pending Payment');
      expect(spyRzpRepo.updatePaymentStatusCalls, 0);
    });
  });
}

class _CapturingCheckoutRepository extends MockCheckoutRepository {
  String? lastOrderNo;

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
    final order = await super.placeOrder(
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
    lastOrderNo = order.orderId;
    return order;
  }
}

class _SpyRazorpayRepository implements RazorpayRepository {
  final bool Function(int attempt)? verifyBehavior;
  int verifyCalls = 0;
  int updatePaymentStatusCalls = 0;

  _SpyRazorpayRepository({this.verifyBehavior});

  @override
  Future<RazorpayOrderSession> createRazorpayOrderSession({
    required String orderNo,
    required double amount,
  }) async {
    return RazorpayOrderSession(
      orderNo: orderNo,
      razorpayOrderId: 'order_fake_1',
      amountInSubunits: (amount * 100).round(),
      currency: 'INR',
      keyId: 'rzp_test_fake',
    );
  }

  @override
  Future<String> createRazorpayOrder({
    required String orderNo,
    required double amount,
  }) async =>
      'order_fake_1';

  @override
  Future<bool> verifyRazorpayPayment({
    required String orderNo,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    verifyCalls++;
    if (verifyBehavior != null) {
      return verifyBehavior!(verifyCalls);
    }
    return true;
  }

  @override
  Future<void> updatePaymentStatus({
    required String orderNo,
    required bool isSuccess,
    String? gatewayTxnId,
  }) async {
    updatePaymentStatusCalls++;
  }
}

class _FakeOrdersRepository implements OrdersRepository {
  final String? Function()? matchOrderNo;
  final String Function(String orderNo)? statusLabelBuilder;
  final String? paymentStatus;
  int getMyOrdersCalls = 0;

  _FakeOrdersRepository({
    this.matchOrderNo,
    this.statusLabelBuilder,
    this.paymentStatus,
  });

  @override
  Future<UserOrdersFeedData> getMyOrders({
    String? filter,
    String? query,
  }) async {
    getMyOrdersCalls++;
    final orderNo = matchOrderNo?.call();
    final label = statusLabelBuilder?.call(orderNo ?? '');
    if (orderNo == null || label == null) {
      return const UserOrdersFeedData(orders: []);
    }
    return UserOrdersFeedData(
      orders: [
        UserOrder(
          id: 'ord_mock',
          orderNo: orderNo,
          category: OrderCategory.purchase,
          statusLabel: label,
          lifecycleBucket: OrderLifecycleBucket.active,
          totalAmount: 299.0,
          paymentStatus: paymentStatus,
        ),
      ],
    );
  }

  @override
  Future<OrderInvoiceDetails?> getOrderInvoice(int orderId) async => null;

  @override
  Future<DownloadedFile> downloadOrderInvoice(int orderId) =>
      throw UnimplementedError();

  @override
  Future<DownloadedFile> downloadMembershipInvoice(String purchaseNo) =>
      throw UnimplementedError();
}

class _SpyRazorpayGateway implements RazorpayGatewayService {
  final RazorpayPaymentResult result;
  int openCalls = 0;

  _SpyRazorpayGateway({required this.result});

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
    openCalls++;
    return result;
  }
}

class _TestPendingSessionNotifier extends AuthSessionNotifier {
  @override
  AuthSession build() => const AuthSession(
        user: AuthUser(
          id: 'u_pending',
          name: 'Pending Tester',
          email: 'pending@example.com',
          phoneNumber: '9455366424',
          token: 'jwt_pending',
          isPhoneVerified: true,
          isKycVerified: false,
          verificationProgress: VerificationProgress(
            isPhoneVerified: true,
            isAadhaarCompleted: true,
            isBankDetailsAdded: true,
            serverKycStatus: ServerKycStatus.pending,
          ),
        ),
        isGuest: false,
      );
}
