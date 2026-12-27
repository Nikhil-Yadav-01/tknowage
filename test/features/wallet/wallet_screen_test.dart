import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/navigation/app_navigator.dart';
import 'package:tknowage/core/navigation/service/app_navigation_service.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_feed_data.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_payouts_data.dart';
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
      expect(find.text('Total Revenue'), findsOneWidget);
      expect(find.text('Pending Payouts'), findsNothing);
      expect(find.text('Total Earned'), findsNothing);
      expect(find.text('Withdraw Funds'), findsNothing);
      expect(find.text('Add Money'), findsNothing);
      expect(find.byTooltip('Payout Methods'), findsNothing);
      expect(find.byType(WalletQuickStatsSection), findsOneWidget);
      expect(find.text('THIS MONTH'), findsOneWidget);
      expect(find.text('TRANSACTIONS'), findsOneWidget);
      expect(find.text('BOOKS SOLD'), findsOneWidget);
      expect(find.text('BOOKS RENTED'), findsOneWidget);
      expect(find.text('1 sale • 2 rentals'), findsOneWidget);
      expect(find.byType(EarningsChartSection), findsOneWidget);
      expect(find.text('Recent Months'), findsOneWidget);
      expect(find.byType(WalletTransactionHistorySection), findsOneWidget);
      expect(find.byType(WalletSecurityCard), findsOneWidget);
      expect(find.text('₹2450.00'), findsOneWidget);
      expect(find.text('Rental Earnings - Atomic Habits'), findsOneWidget);
    });

    testWidgets(
        'shows GST breakdown only when GST > 0 and renders By Date single-point chart & COD metadata',
        (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final delayedRepo = DelayedWalletRepository();
      await tester.pumpWidget(
        createWalletScreenTestApp(repository: delayedRepo),
      );
      delayedRepo.completer.complete(
        const WalletFeedData(
          availableBalance: 236,
          pendingPayouts: 0,
          totalEarned: 236,
          monthlyRevenue: 236,
          totalTransactions: 1,
          totalSalesTransactions: 1,
          totalRentalTransactions: 0,
          booksSold: 2,
          booksRented: 0,
          revenueBeforeGst: 200,
          gstAmount: 36,
          salesRevenue: 236,
          rentalRevenue: 0,
          earningsTrendSubtitle: 'By Date',
          earningsPoints: [EarningsDataPoint(label: '26 Dec', amount: 236)],
          transactions: [
            WalletTransactionItem(
              id: 'ORD-1173',
              title: 'Abdul Kalam',
              date: '26 Dec 2026',
              status: 'Confirmed',
              amount: '+₹236.00',
              type: TransactionType.credit,
              category: TransactionCategory.other,
              paymentStatus: 'Pending',
              paymentMode: 'Cash On Delivery',
              quantity: 2,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Before GST: ₹200.00 • GST: ₹36.00'),
        findsOneWidget,
      );
      expect(find.text('By Date'), findsOneWidget);
      expect(find.text('26 Dec'), findsOneWidget);

      await tester.ensureVisible(find.text('Abdul Kalam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abdul Kalam'));
      await tester.pumpAndSettle();
      expect(find.text('Payment Status'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Payment Mode'), findsOneWidget);
      expect(find.text('Cash On Delivery'), findsOneWidget);
      expect(find.text('Quantity'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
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
      expect(find.text('View All'), findsNothing);
    });

    testWidgets(
        'caps inline preview at 5 items, navigates on View All, and opens details sheet on tap',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final spyNav = _SpyWalletNav();
      final prevNav = AppNavigator.service;
      AppNavigator.service = spyNav;
      addTearDown(() => AppNavigator.service = prevNav);

      final delayedRepo = DelayedWalletRepository();
      await tester.pumpWidget(
        createWalletScreenTestApp(repository: delayedRepo),
      );
      delayedRepo.completer.complete(
        WalletFeedData(
          availableBalance: 1200,
          pendingPayouts: 0,
          totalEarned: 1200,
          transactions: List.generate(
            7,
            (i) => WalletTransactionItem(
              id: 'TXN-${i + 1}',
              title: 'Payout #${i + 1}',
              date: 'Dec ${10 + i}, 2026',
              status: i.isEven ? 'Completed' : 'Processing',
              amount: '+₹${100 * (i + 1)}.00',
              type: i.isEven
                  ? TransactionType.credit
                  : TransactionType.processing,
              category: TransactionCategory.bookRental,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payout #1'), findsOneWidget);
      expect(find.text('Payout #5'), findsOneWidget);
      expect(find.text('Payout #6'), findsNothing);
      expect(find.text('View All'), findsOneWidget);

      await tester.tap(find.text('View All'));
      await tester.pump();
      expect(spyNav.transactionsCalls, 1);

      await tester.tap(find.text('Payout #1'));
      await tester.pumpAndSettle();
      expect(find.text('Reference ID'), findsOneWidget);
      expect(find.text('TXN-1'), findsOneWidget);
      expect(find.text('Book Rental'), findsOneWidget);
    });
  });
}

class _SpyWalletNav extends Fake implements AppNavigationService {
  int transactionsCalls = 0;

  @override
  void toWalletTransactions(BuildContext context) {
    transactionsCalls++;
  }
}
