import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:tknowage/features/wallet/presentation/wallet_payouts_screen.dart';
import 'package:tknowage/features/wallet/presentation/widgets/earnings_chart_section.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_payouts_loading_skeleton.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_recent_activity.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_security_card.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_statistics_section.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedWalletPayoutsRepository extends MockWalletRepository {
  final Completer<WalletPayoutsData> completer =
      Completer<WalletPayoutsData>();

  @override
  Future<WalletPayoutsData> getPayoutsData() => completer.future;
}

class FailingWalletPayoutsRepository extends MockWalletRepository {
  bool shouldSucceed = false;

  @override
  Future<WalletPayoutsData> getPayoutsData() async {
    if (!shouldSucceed) {
      throw const ServerFailure('Could not load wallet payouts.');
    }
    return super.getPayoutsData();
  }
}

Widget createWalletPayoutsScreenTestApp({
  required WalletRepository repository,
}) {
  return ProviderScope(
    overrides: [
      walletRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const WalletPayoutsScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('WalletPayoutsScreen Widget Tests', () {
    testWidgets('renders loading skeleton while wallet payouts data is loading',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedWalletPayoutsRepository();

      await tester.pumpWidget(
        createWalletPayoutsScreenTestApp(repository: delayedRepo),
      );
      await tester.pump();

      expect(find.byType(WalletPayoutsLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        MockWalletRepository().getPayoutsData(),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full wallet and payouts layout on data arrival',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createWalletPayoutsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WalletBalanceCard), findsOneWidget);
      expect(find.byType(WalletStatisticsSection), findsOneWidget);
      expect(find.byType(EarningsChartSection), findsOneWidget);
      expect(find.byType(WalletRecentActivitySection), findsOneWidget);
      expect(find.byType(WalletSecurityCard), findsOneWidget);

      expect(find.text('Total Balance'), findsOneWidget);
      expect(find.text('Recent Activity'), findsOneWidget);
      expect(find.text('Withdraw'), findsOneWidget);
    });

    testWidgets('renders error view and recovers on retry', (tester) async {
      tester.view.physicalSize = const Size(850, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingWalletPayoutsRepository();

      await tester.pumpWidget(
        createWalletPayoutsScreenTestApp(repository: failingRepo),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Could not load wallet payouts.'), findsOneWidget);

      // Now set repo to succeed and tap retry
      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(WalletBalanceCard), findsOneWidget);
      expect(find.text('Total Balance'), findsOneWidget);
    });

    testWidgets(
        'submits withdrawal request via bottom sheet and displays success snackbar',
        (tester) async {
      tester.view.physicalSize = const Size(850, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = MockWalletRepository();

      await tester.pumpWidget(
        createWalletPayoutsScreenTestApp(repository: repo),
      );
      await tester.pumpAndSettle();

      final withdrawButton = find.text('Withdraw');
      expect(withdrawButton, findsOneWidget);

      await tester.tap(withdrawButton);
      await tester.pumpAndSettle();

      // Verify bottom sheet is open
      expect(find.text('Withdraw Funds'), findsOneWidget);

      // Enter valid amount
      final amountField = find.byType(TextFormField);
      expect(amountField, findsOneWidget);
      await tester.enterText(amountField, '100');
      await tester.pump();

      // Submit Continue
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(
        find.text('Withdrawal request of \$100.0 submitted successfully'),
        findsOneWidget,
      );
    });
  });
}
