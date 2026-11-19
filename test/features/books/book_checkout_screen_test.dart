import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/data/repositories/checkout_repository_provider.dart';
import 'package:tknowage/features/books/data/repositories/mock_checkout_repository.dart';
import 'package:tknowage/features/books/domain/repositories/checkout_repository.dart';
import 'package:tknowage/features/books/presentation/book_checkout_screen.dart';

void main() {
  Widget buildTestableScreen({
    CheckoutRepository? repository,
  }) {
    return ProviderScope(
      overrides: [
        checkoutRepositoryProvider.overrideWithValue(
          repository ?? MockCheckoutRepository(),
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
    testWidgets('renders checkout form fields and book summary',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Delivery Details'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Mobile Number'), findsOneWidget);
      expect(find.text('Delivery Address'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('Book Rental'), findsOneWidget);
      expect(find.text('Confirm & Place Order (₹105)'), findsOneWidget);
    });

    testWidgets('shows validation errors when fields are empty',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Enter your name'), findsOneWidget);
      expect(find.text('Enter 10-digit mobile number'), findsOneWidget);
      expect(find.text('Enter delivery address'), findsOneWidget);
    });

    testWidgets(
        'submits valid form and displays order confirmation dialog',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildTestableScreen());
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Jane Doe',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile Number'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Delivery Address'),
        '123 Baker Street, London',
      );

      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pumpAndSettle();

      expect(find.text('Order Confirmed!'), findsOneWidget);
      expect(find.text('Total Paid: ₹105'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);
    });

    testWidgets('shows error snackbar when checkout fails', (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = MockCheckoutRepository(shouldThrow: true);

      await tester.pumpWidget(buildTestableScreen(repository: failingRepo));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Jane Doe',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile Number'),
        '9876543210',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Delivery Address'),
        '123 Baker Street, London',
      );

      await tester.tap(find.text('Confirm & Place Order (₹105)'));
      await tester.pumpAndSettle();

      expect(find.text('Checkout failed. Please try again.'), findsOneWidget);
    });
  });
}
