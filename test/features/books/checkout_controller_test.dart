import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/books/data/repositories/checkout_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_checkout_repository.dart';
import 'package:tknowage/features/books/domain/models/razorpay_payment_result.dart';
import 'package:tknowage/features/books/presentation/providers/checkout_controller.dart';
import 'package:tknowage/features/wallet/data/repositories/fake_razorpay_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/razorpay_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/repositories/razorpay_gateway_service.dart';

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
      final spyGateway = _SpyRazorpayGateway(
        result: const RazorpayPaymentResult.failure('Payment cancelled by user.'),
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
    });
  });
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
