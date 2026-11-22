import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/models/payment_verification_data.dart';
import 'package:tknowage/features/wallet/domain/models/payout_methods_data.dart';
import 'package:tknowage/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:tknowage/features/wallet/presentation/payment_verification_screen.dart';
import 'package:tknowage/features/wallet/presentation/widgets/payment_verification_loading_skeleton.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedPaymentVerificationRepository extends MockWalletRepository {
  final Completer<PaymentVerificationData> completer =
      Completer<PaymentVerificationData>();

  @override
  Future<PaymentVerificationData> getPaymentVerificationData(
    PaymentVerificationQuery query,
  ) =>
      completer.future;
}

class FailingPaymentVerificationRepository extends MockWalletRepository {
  bool shouldSucceed = false;

  @override
  Future<PaymentVerificationData> getPaymentVerificationData(
    PaymentVerificationQuery query,
  ) async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load payment verification details.');
    }
    return super.getPaymentVerificationData(query);
  }
}

class TestPaymentVerificationNavigationService extends Fake
    implements AppNavigationService {
  bool didNavigateToPayoutMethods = false;
  bool didPop = false;
  PayoutMethodItem? passedInitialBank;
  String? passedInitialUpi;
  bool? passedDefaultToUpi;

  @override
  void toPayoutMethods(
    BuildContext context, {
    PayoutMethodItem? initialBank,
    String? initialUpi,
    bool defaultToUpi = false,
  }) {
    didNavigateToPayoutMethods = true;
    passedInitialBank = initialBank;
    passedInitialUpi = initialUpi;
    passedDefaultToUpi = defaultToUpi;
  }

  @override
  void pop<T>(BuildContext context, [T? result]) {
    didPop = true;
  }
}

Widget createPaymentVerificationScreenTestApp({
  required WalletRepository repository,
}) {
  return ProviderScope(
    overrides: [
      walletRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: PaymentVerificationScreen(
          bankName: 'HDFC Bank',
          accountLast4: '4321',
          accountHolder: 'Rahul Sharma',
          accountType: 'Savings',
          ifsc: 'HDFC0001234',
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() => HttpOverrides.global = null);

  group('PaymentVerificationScreen Widget Tests', () {
    testWidgets('renders loading skeleton while payment verification is loading',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final delayedRepo = DelayedPaymentVerificationRepository();

      await tester.pumpWidget(
        createPaymentVerificationScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(PaymentVerificationLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const PaymentVerificationData(
          bankName: 'HDFC Bank',
          accountLast4: '4321',
          accountHolder: 'Rahul Sharma',
          accountType: 'Savings',
          ifsc: 'HDFC0001234',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(PaymentVerificationLoadingSkeleton), findsNothing);
      expect(find.text('Payment Verification'), findsOneWidget);
    });

    testWidgets('renders full payment verification layout on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = MockWalletRepository();

      await tester.pumpWidget(
        createPaymentVerificationScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Phase 5 of 6'), findsOneWidget);
      expect(find.text('Bank Verification'), findsOneWidget);
      expect(find.text('Payment Verification'), findsOneWidget);
      expect(find.text('Bank Account Added'), findsOneWidget);
      expect(find.textContaining('•••• 4321'), findsOneWidget);
      expect(find.text('UPI Verification'), findsOneWidget);
      expect(find.text('Preferred Payout Method'), findsOneWidget);
      expect(find.text('Continue to Final Step'), findsOneWidget);
      expect(find.text('Back to Bank Details'), findsOneWidget);
    });

    testWidgets('enters and verifies valid UPI ID, showing feedback snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = MockWalletRepository();

      await tester.pumpWidget(
        createPaymentVerificationScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      await tester.enterText(textField, 'rahul@okaxis');
      await tester.pump();

      final verifyBtn = find.widgetWithText(FilledButton, 'Verify');
      expect(verifyBtn, findsOneWidget);
      await tester.tap(verifyBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('UPI ID format valid'), findsOneWidget);
    });

    testWidgets(
        'shows error snackbar when attempting to continue with unverified preferred UPI',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = MockWalletRepository();

      await tester.pumpWidget(
        createPaymentVerificationScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Toggle prefer UPI switch
      final switchWidget = find.byType(Switch);
      expect(switchWidget, findsOneWidget);
      await tester.tap(switchWidget);
      await tester.pump();

      // Tap Continue to Final Step
      final continueBtn = find.text('Continue to Final Step');
      await tester.tap(continueBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('Please validate your UPI ID first.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'navigates to payout methods on continue with default bank selection',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = MockWalletRepository();
      final mockNav = TestPaymentVerificationNavigationService();
      final originalService = AppNavigator.service;
      AppNavigator.service = mockNav;
      addTearDown(() => AppNavigator.service = originalService);

      await tester.pumpWidget(
        createPaymentVerificationScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final continueBtn = find.text('Continue to Final Step');
      await tester.tap(continueBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(mockNav.didNavigateToPayoutMethods, true);
      expect(mockNav.passedInitialBank?.title, contains('4321'));
      expect(mockNav.passedDefaultToUpi, false);
    });

    testWidgets('taps Back to Bank Details and pops navigator',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = MockWalletRepository();
      final mockNav = TestPaymentVerificationNavigationService();
      final originalService = AppNavigator.service;
      AppNavigator.service = mockNav;
      addTearDown(() => AppNavigator.service = originalService);

      await tester.pumpWidget(
        createPaymentVerificationScreenTestApp(repository: repository),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final backBtn = find.text('Back to Bank Details');
      await tester.tap(backBtn);
      await tester.pump();

      expect(mockNav.didPop, true);
    });

    testWidgets('renders error view and recovers on retry', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final failingRepo = FailingPaymentVerificationRepository();

      await tester.pumpWidget(
        createPaymentVerificationScreenTestApp(repository: failingRepo),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsOneWidget);

      failingRepo.shouldSucceed = true;
      final retryBtn = find.text('Try Again');
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(ErrorView), findsNothing);
      expect(find.text('Payment Verification'), findsOneWidget);
    });
  });
}
