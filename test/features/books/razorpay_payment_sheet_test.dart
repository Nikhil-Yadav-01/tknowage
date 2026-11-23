import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/books/domain/models/razorpay_payment_result.dart';
import 'package:tknowage/features/books/presentation/widgets/razorpay_payment_sheet.dart';

void main() {
  group('RazorpayPaymentSheet Widget Tests', () {
    testWidgets('renders Razorpay header, book details, amount, and payment methods',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: RazorpayPaymentSheet(
              amount: 299.0,
              bookTitle: 'Atomic Habits',
              razorpayOrderId: 'order_test_123',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Razorpay Trusted Business'), findsOneWidget);
      expect(find.text('Atomic Habits'), findsOneWidget);
      expect(find.text('₹299'), findsOneWidget);
      expect(find.text('SIMULATION'), findsOneWidget);
      expect(find.text('Select Payment Method'), findsOneWidget);
      expect(find.text('UPI'), findsOneWidget);
      expect(find.text('Cards'), findsOneWidget);
      expect(find.text('Netbanking'), findsOneWidget);
      expect(find.text('Pay ₹299'), findsOneWidget);
      expect(find.text('Simulate Payment Failure'), findsOneWidget);
    });

    testWidgets('switching payment method updates selection', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: RazorpayPaymentSheet(
              amount: 150.0,
              bookTitle: 'Deep Work',
              razorpayOrderId: 'order_test_456',
            ),
          ),
        ),
      );
      await tester.pump();

      // Initially UPI is checked
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);

      // Tap 'Cards' method
      await tester.tap(find.text('Cards'));
      await tester.pump();

      // Cards should now be checked
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    });

    testWidgets('tapping Pay returns successful RazorpayPaymentResult',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      RazorpayPaymentResult? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    result = await RazorpayPaymentSheet.show(
                      context,
                      amount: 250.0,
                      bookTitle: 'Clean Code',
                      razorpayOrderId: 'order_fake_999',
                    );
                  },
                  child: const Text('Open Sheet'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      // Open sheet
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Pay ₹250'), findsOneWidget);

      // Tap Pay
      await tester.tap(find.text('Pay ₹250'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.success, true);
      expect(result!.razorpayOrderId, 'order_fake_999');
      expect(result!.razorpayPaymentId!.startsWith('pay_sim_'), true);
    });

    testWidgets('tapping Simulate Payment Failure returns failed result',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      RazorpayPaymentResult? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    result = await RazorpayPaymentSheet.show(
                      context,
                      amount: 250.0,
                      bookTitle: 'Clean Code',
                      razorpayOrderId: 'order_fake_999',
                    );
                  },
                  child: const Text('Open Sheet'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      // Open sheet
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      // Tap Simulate Failure
      await tester.tap(find.text('Simulate Payment Failure'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.success, false);
      expect(result!.errorMessage, contains('declined'));
    });
  });
}
