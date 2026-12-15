import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/address/data/repositories/address_repository_provider.dart';
import 'package:tknowage/features/address/data/repositories/mock_address_repository.dart';
import 'package:tknowage/features/address/domain/repositories/address_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/books/data/repositories/checkout_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_checkout_repository.dart';
import 'package:tknowage/features/books/domain/models/checkout_order.dart';
import 'package:tknowage/features/books/domain/models/razorpay_payment_result.dart';
import 'package:tknowage/features/books/domain/repositories/checkout_repository.dart';
import 'package:tknowage/features/books/presentation/book_checkout_screen.dart';
import 'package:tknowage/features/books/presentation/widgets/checkout_address_selector.dart';
import 'package:tknowage/features/wallet/data/repositories/fake_razorpay_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/razorpay_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/repositories/razorpay_gateway_service.dart';
import 'package:tknowage/features/wallet/domain/repositories/razorpay_repository.dart';

class _TestRazorpayGateway implements RazorpayGatewayService {
  RazorpayPaymentResult nextResult;
  int openCount = 0;

  _TestRazorpayGateway({
    this.nextResult = const RazorpayPaymentResult(
      success: true,
      razorpayOrderId: 'order_rzp_test_1',
      razorpayPaymentId: 'pay_rzp_live_123',
      razorpaySignature: 'sig_live_123',
    ),
  });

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
    openCount++;
    return nextResult;
  }
}

void main() {
  Widget buildTestableScreen({
    CheckoutRepository? checkoutRepository,
    AddressRepository? addressRepository,
    RazorpayRepository? razorpayRepository,
    RazorpayGatewayService? razorpayGateway,
    double total = 600.0,
    bool emptyProfile = false,
  }) {
    return ProviderScope(
      overrides: [
        authSessionProvider.overrideWith(
          () => _TestVerifiedSessionNotifier(emptyProfile: emptyProfile),
        ),
        checkoutRepositoryProvider.overrideWithValue(
          checkoutRepository ?? MockCheckoutRepository(),
        ),
        addressRepositoryProvider.overrideWithValue(
          addressRepository ?? MockAddressRepository(),
        ),
        razorpayRepositoryProvider.overrideWithValue(
          razorpayRepository ??
              const FakeRazorpayRepository(simulatedDelay: Duration.zero),
        ),
        razorpayGatewayProvider.overrideWithValue(
          razorpayGateway ?? _TestRazorpayGateway(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: BookCheckoutScreen(
          bookTitle: 'Atomic Habits',
          total: total,
          isRental: true,
        ),
      ),
    );
  }

  group('BookCheckoutScreen Widget Tests', () {
    testWidgets(
        'renders pre-filled user details, coupons, payment modes, and address selector',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen(total: 105.0));
      await tester.pumpAndSettle();

      expect(find.text('Delivery Details'), findsOneWidget);
      expect(find.text('Verified Tester'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.byType(CheckoutAddressSelector), findsOneWidget);
      expect(find.text('Apply Coupon'), findsOneWidget);
      expect(find.text('Pay Online (Razorpay)'), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('Confirm & Place Order (₹105)'), findsOneWidget);
    });

    testWidgets(
        'saved address selection auto-populates delivery address and switches on tap',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pumpAndSettle();

      final homeAddress = MockAddressRepository.defaultAddresses[0].address;
      expect(find.text(homeAddress), findsOneWidget);

      await tester.tap(find.text('Work'));
      await tester.pumpAndSettle();

      final workAddress = MockAddressRepository.defaultAddresses[1].address;
      expect(find.text(workAddress), findsOneWidget);
    });

    testWidgets('shows validation errors when fields are empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildTestableScreen(
          addressRepository: MockAddressRepository(returnEmpty: true),
          emptyProfile: true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm & Place Order (₹600)'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your name'), findsOneWidget);
      expect(find.text('Enter 10-digit mobile number'), findsOneWidget);
      expect(find.text('Enter delivery address'), findsOneWidget);
    });

    testWidgets('applying coupon updates payable total cleanly', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen(total: 600.0));
      await tester.pumpAndSettle();

      await tester.tap(find.text('WELCOME20 (20% OFF)'));
      await tester.pumpAndSettle();

      expect(find.text('WELCOME20 applied (Saved ₹120)'), findsOneWidget);
      expect(find.text('Confirm & Place Order (₹480)'), findsOneWidget);
    });

    testWidgets(
        'Cash on Delivery places order directly without launching Razorpay SDK and navigates to OrderSuccessScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final previousNav = AppNavigator.service;
      final spyNav = _SpyCheckoutNavigationService();
      AppNavigator.service = spyNav;
      addTearDown(() => AppNavigator.service = previousNav);

      final gateway = _TestRazorpayGateway();
      await tester.pumpWidget(
        buildTestableScreen(total: 250.0, razorpayGateway: gateway),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cash on Delivery'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm & Place Order (₹250)'));
      await tester.pumpAndSettle();

      expect(gateway.openCount, 0);
      expect(spyNav.successOrder, isNotNull);
      expect(spyNav.successOrder?.paymentModeId, 2);
      expect(spyNav.successOrder?.paymentMethod, 'Cash on Delivery');
    });

    testWidgets(
        'Online Razorpay opens real gateway SDK and navigates to OrderSuccessScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final previousNav = AppNavigator.service;
      final spyNav = _SpyCheckoutNavigationService();
      AppNavigator.service = spyNav;
      addTearDown(() => AppNavigator.service = previousNav);

      final gateway = _TestRazorpayGateway();
      await tester.pumpWidget(
        buildTestableScreen(total: 105.0, razorpayGateway: gateway),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pumpAndSettle();

      expect(gateway.openCount, 1);
      expect(spyNav.successOrder, isNotNull);
      expect(spyNav.successOrder?.paymentId, 'pay_rzp_live_123');
      expect(spyNav.successOrder?.paymentMethod, 'Razorpay');
    });

    testWidgets(
        'Razorpay payment cancellation shows error snackbar and retains form state',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final gateway = _TestRazorpayGateway(
        nextResult: const RazorpayPaymentResult.failure(
          'Payment declined by bank.',
        ),
      );
      await tester.pumpWidget(
        buildTestableScreen(total: 105.0, razorpayGateway: gateway),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Jane Doe',
      );
      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pumpAndSettle();

      expect(gateway.openCount, 1);
      expect(find.text('Payment declined by bank.'), findsOneWidget);
      expect(find.text('Jane Doe'), findsOneWidget);
      expect(find.text('Confirm & Place Order (₹105)'), findsOneWidget);
    });
  });
}

class _TestVerifiedSessionNotifier extends AuthSessionNotifier {
  final bool emptyProfile;

  _TestVerifiedSessionNotifier({this.emptyProfile = false});

  @override
  AuthSession build() => AuthSession(
        user: AuthUser(
          id: 'u_verified',
          name: emptyProfile ? '' : 'Verified Tester',
          email: 'verified@example.com',
          phoneNumber: emptyProfile ? '' : '9876543210',
          token: 'jwt_verified',
          isPhoneVerified: true,
          isKycVerified: true,
        ),
        isGuest: false,
      );
}

class _SpyCheckoutNavigationService extends Fake
    implements AppNavigationService {
  CheckoutOrder? successOrder;

  @override
  void toOrderSuccess(BuildContext context, {required CheckoutOrder order}) {
    successOrder = order;
  }
}
