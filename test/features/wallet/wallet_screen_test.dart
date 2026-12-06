import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_feed_data.dart';
import 'package:tknowage/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:tknowage/features/wallet/presentation/wallet_screen.dart';
import 'package:tknowage/features/wallet/presentation/widgets/earnings_chart_section.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_loading_skeleton.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_quick_stats.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_security_card.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_summary_card.dart';
import 'package:tknowage/features/wallet/presentation/widgets/wallet_transaction_history.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';
import 'package:tknowage/shared/presentation/components/error_view.dart';

class DelayedWalletRepository extends MockWalletRepository {
  final Completer<WalletFeedData> completer = Completer<WalletFeedData>();

  @override
  Future<WalletFeedData> getWalletFeed() => completer.future;
}

class FailingWalletRepository extends MockWalletRepository {
  int callCount = 0;
  bool shouldSucceed = false;

  @override
  Future<WalletFeedData> getWalletFeed() async {
    callCount++;
    if (!shouldSucceed) {
      throw const SocketException('Connection lost');
    }
    return super.getWalletFeed();
  }
}

Widget createWalletScreenTestApp({
  required WalletRepository repository,
}) {
  return ProviderScope(
    overrides: [
      walletRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const WalletScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('WalletScreen Widget Tests', () {
    testWidgets('renders loading skeleton when state is loading', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedWalletRepository();

      await tester.pumpWidget(
        createWalletScreenTestApp(repository: delayedRepo),
      );

      await tester.pump();
      expect(find.byType(WalletLoadingSkeleton), findsOneWidget);

      delayedRepo.completer.complete(
        const WalletFeedData(
          availableBalance: 0,
          pendingPayouts: 0,
          totalEarned: 0,
          transactions: [],
        ),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('renders full wallet feed on data arrival', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createWalletScreenTestApp(repository: MockWalletRepository()),
      );

      await tester.pumpAndSettle();

      expect(find.byType(WalletSummaryCard), findsOneWidget);
      expect(find.text('Total Earnings'), findsOneWidget);
      expect(find.text('Withdraw Funds'), findsNothing);
      expect(find.text('Add Money'), findsNothing);
      expect(find.byTooltip('Payout Methods'), findsNothing);
      expect(find.byType(WalletQuickStatsSection), findsOneWidget);
      expect(find.byType(EarningsChartSection), findsOneWidget);
      expect(find.byType(WalletTransactionHistorySection), findsOneWidget);
      expect(find.byType(WalletSecurityCard), findsOneWidget);
      expect(find.text('₹2450.00'), findsOneWidget);
      expect(find.text('Rental Earnings - Atomic Habits'), findsOneWidget);
    });

    testWidgets('renders error view on failure, and recovers when retry tapped',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final failingRepo = FailingWalletRepository();

      await tester.pumpWidget(
        createWalletScreenTestApp(repository: failingRepo),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(failingRepo.callCount, 1);

      failingRepo.shouldSucceed = true;
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);
      expect(find.byType(WalletSummaryCard), findsOneWidget);
      expect(failingRepo.callCount, 2);
    });

    testWidgets(
        'renders zeroed wallet dashboard instead of empty view when wallet feed is zero',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        createWalletScreenTestApp(
          repository: MockWalletRepository(returnEmpty: true),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsNothing);
      expect(find.byType(WalletSummaryCard), findsOneWidget);
      expect(find.byType(WalletQuickStatsSection), findsOneWidget);
      expect(find.byType(WalletTransactionHistorySection), findsOneWidget);
      expect(find.byType(WalletSecurityCard), findsOneWidget);
      expect(find.text('₹0.00'), findsWidgets);
      expect(find.text('No transactions yet'), findsOneWidget);
    });
  });
}
