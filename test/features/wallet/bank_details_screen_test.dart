import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:tknowage/features/wallet/presentation/bank_details_screen.dart';

class TestNavigationService extends Fake implements AppNavigationService {
  String? lastBankName;
  String? lastAccountLast4;
  String? lastAccountHolder;
  String? lastIfsc;

  @override
  void toPaymentVerification(
    BuildContext context, {
    required String bankName,
    required String accountLast4,
    required String accountHolder,
    required String accountType,
    required String ifsc,
  }) {
    lastBankName = bankName;
    lastAccountLast4 = accountLast4;
    lastAccountHolder = accountHolder;
    lastIfsc = ifsc;
  }
}

Widget createBankDetailsScreenTestApp({
  required WalletRepository repository,
}) {
  return ProviderScope(
    overrides: [
      walletRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: BankDetailsScreen(),
      ),
    ),
  );
}

void main() {
  setUpAll(() => HttpOverrides.global = null);

  group('BankDetailsScreen Widget Tests', () {
    testWidgets('renders all bank form fields and security notice',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createBankDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bank Details'), findsOneWidget);
      expect(find.text('Account Holder Name'), findsOneWidget);
      expect(find.text('IFSC Code'), findsOneWidget);
      expect(find.text('Account Number'), findsOneWidget);
      expect(find.text('Confirm Number'), findsOneWidget);
      expect(find.text('Account Type'), findsOneWidget);
      expect(find.text('Savings'), findsOneWidget);
      expect(find.text('Current'), findsOneWidget);
      expect(find.text('Verify Account'), findsOneWidget);
      expect(find.byType(BankSecurityNoticeCard), findsOneWidget);
    });

    testWidgets('shows validation errors when fields are empty',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createBankDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      // Tap Verify Account with empty form
      final verifyButton = find.text('Verify Account');
      await tester.tap(verifyButton);
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid 11-character IFSC code'), findsOneWidget);
      expect(find.text('Enter a 9–18 digit account number'), findsOneWidget);
    });

    testWidgets('shows mismatch warning when account numbers do not match',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createBankDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final textFields = find.byType(TextFormField);
      expect(textFields, findsNWidgets(4));

      // 0: Holder, 1: IFSC, 2: Account Number, 3: Confirm Number
      await tester.enterText(textFields.at(0), 'Alex Reader');
      await tester.enterText(textFields.at(1), 'HDFC0001234');
      await tester.enterText(textFields.at(2), '123456789012');
      await tester.enterText(textFields.at(3), '987654321098');
      await tester.pump();

      await tester.tap(find.text('Verify Account'));
      await tester.pumpAndSettle();

      expect(find.text('Account numbers do not match'), findsOneWidget);
    });

    testWidgets('toggles obscure number text visibility', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createBankDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final toggleButton = find.text('Show number');
      expect(toggleButton, findsOneWidget);

      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      expect(find.text('Hide number'), findsOneWidget);
    });

    testWidgets('submits valid form and navigates to payment verification',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final originalService = AppNavigator.service;
      final testNavService = TestNavigationService();
      AppNavigator.service = testNavService;
      addTearDown(() => AppNavigator.service = originalService);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createBankDetailsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final textFields = find.byType(TextFormField);

      // Enter valid form details
      await tester.enterText(textFields.at(0), 'Alex Reader');
      await tester.enterText(textFields.at(1), 'HDFC0001234');
      await tester.enterText(textFields.at(2), '123456789012');
      await tester.enterText(textFields.at(3), '123456789012');
      await tester.pump();

      await tester.tap(find.text('Verify Account'));
      await tester.pumpAndSettle();

      expect(testNavService.lastAccountHolder, 'Alex Reader');
      expect(testNavService.lastIfsc, 'HDFC0001234');
      expect(testNavService.lastAccountLast4, '9012');
      expect(testNavService.lastBankName, 'HDFC Bank');
    });
  });
}
