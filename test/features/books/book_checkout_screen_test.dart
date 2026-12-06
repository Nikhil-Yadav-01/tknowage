import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/address/data/repositories/address_repository_provider.dart';
import 'package:tknowage/features/address/data/repositories/mock_address_repository.dart';
import 'package:tknowage/features/address/domain/repositories/address_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_session.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:tknowage/features/books/data/repositories/checkout_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_checkout_repository.dart';
import 'package:tknowage/features/books/domain/repositories/checkout_repository.dart';
import 'package:tknowage/features/books/presentation/book_checkout_screen.dart';
import 'package:tknowage/features/books/presentation/widgets/checkout_address_selector.dart';
import 'package:tknowage/features/wallet/data/repositories/fake_razorpay_repository.dart';
import 'package:tknowage/features/wallet/domain/repositories/razorpay_repository.dart';

void main() {
  Widget buildTestableScreen({
    CheckoutRepository? checkoutRepository,
    AddressRepository? addressRepository,
    RazorpayRepository? razorpayRepository,
  }) {
    return ProviderScope(
      overrides: [
        authSessionProvider.overrideWith(_TestVerifiedSessionNotifier.new),
        checkoutRepositoryProvider.overrideWithValue(
          checkoutRepository ?? MockCheckoutRepository(),
        ),
        addressRepositoryProvider.overrideWithValue(
          addressRepository ?? MockAddressRepository(),
        ),
        razorpayRepositoryProvider.overrideWithValue(
          razorpayRepository ?? const FakeRazorpayRepository(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const BookCheckoutScreen(
          bookTitle: 'Atomic Habits',
          total: 105.0,
          isRental: true,
        ),
      ),
    );
  }

  group('BookCheckoutScreen Widget Tests', () {
    testWidgets('renders checkout form fields, book summary, and address selector',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pumpAndSettle();

      expect(find.text('Delivery Details'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Mobile Number'), findsOneWidget);
      expect(find.text('Delivery Address'), findsOneWidget);
      expect(find.byType(CheckoutAddressSelector), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('Book Rental'), findsOneWidget);
      expect(find.text('Confirm & Place Order (₹105)'), findsOneWidget);
    });

    testWidgets('saved address selection auto-populates delivery address and switches on tap',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pumpAndSettle();

      // Default address (Home) should be pre-filled
      final homeAddress = MockAddressRepository.defaultAddresses[0].address;
      expect(find.text(homeAddress), findsOneWidget);

      // Tap 'Work' chip
      await tester.tap(find.text('Work'));
      await tester.pumpAndSettle();

      // Field should now contain the Work address
      final workAddress = MockAddressRepository.defaultAddresses[1].address;
      expect(find.text(workAddress), findsOneWidget);
    });

    testWidgets('shows validation errors when fields are empty', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Use empty address repository so address starts empty
      await tester.pumpWidget(
        buildTestableScreen(
          addressRepository: MockAddressRepository(returnEmpty: true),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your name'), findsOneWidget);
      expect(find.text('Enter 10-digit mobile number'), findsOneWidget);
      expect(find.text('Enter delivery address'), findsOneWidget);
    });

    testWidgets(
        'submits valid form, opens Razorpay payment modal, and displays order confirmation dialog upon payment success',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Jane Doe',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile Number'),
        '9876543210',
      );

      // Address is already pre-filled from Home default address
      // Tap Confirm & Place Order to open simulated Razorpay Payment Sheet
      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pumpAndSettle();

      // Razorpay Payment Sheet should be open
      expect(find.text('Razorpay Trusted Business'), findsOneWidget);
      expect(find.text('Pay ₹105'), findsOneWidget);

      // Tap 'Pay ₹105' to simulate payment completion
      await tester.tap(find.text('Pay ₹105'));
      await tester.pumpAndSettle();

      // Order Confirmed dialog should now appear
      expect(find.text('Order Confirmed!'), findsOneWidget);
      expect(find.text('Total Paid: ₹105'), findsOneWidget);
      expect(find.textContaining('Razorpay Payment ID: pay_sim_'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);
    });

    testWidgets('simulated Razorpay payment failure shows error snackbar and retains form state',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Jane Doe',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile Number'),
        '9876543210',
      );

      // Tap Confirm to open Razorpay sheet
      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pumpAndSettle();

      expect(find.text('Simulate Payment Failure'), findsOneWidget);

      // Tap Simulate Payment Failure
      await tester.tap(find.text('Simulate Payment Failure'));
      await tester.pumpAndSettle();

      // Error snackbar should be shown
      expect(find.text('Payment declined by simulated bank.'), findsOneWidget);

      // Form remains visible with entered data intact
      expect(find.text('Jane Doe'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.text('Confirm & Place Order (₹105)'), findsOneWidget);
    });
  });
}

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
