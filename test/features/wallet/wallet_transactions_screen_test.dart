import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/features/wallet/data/repositories/mock_wallet_repository.dart';
import 'package:tknowage/features/wallet/data/repositories/wallet_repository_provider.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_feed_data.dart';
import 'package:tknowage/features/wallet/domain/models/wallet_transaction_item.dart';
import 'package:tknowage/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:tknowage/features/wallet/presentation/wallet_transactions_screen.dart';
import 'package:tknowage/shared/presentation/components/empty_view.dart';

class _DelayedTxRepo extends MockWalletRepository {
  final Completer<WalletFeedData> completer = Completer<WalletFeedData>();

  @override
  Future<WalletFeedData> getWalletFeed() => completer.future;
}

Widget _buildApp(WalletRepository repo) {
  return ProviderScope(
    overrides: [walletRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: const WalletTransactionsScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  group('WalletTransactionsScreen Widget Tests', () {
    testWidgets('renders all transactions, filters by status chip and search, and opens details sheet',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _DelayedTxRepo();
      await tester.pumpWidget(_buildApp(repo));
      repo.completer.complete(
        const WalletFeedData(
          availableBalance: 900,
          pendingPayouts: 200,
          totalEarned: 1100,
          transactions: [
            WalletTransactionItem(
              id: 'TXN-101',
              title: 'Rental Payout - Clean Code',
              date: 'Dec 14, 2026',
              status: 'Completed',
              amount: '+₹450.00',
              type: TransactionType.credit,
              category: TransactionCategory.bookRental,
            ),
            WalletTransactionItem(
              id: 'TXN-102',
              title: 'Bank Withdrawal',
              date: 'Dec 12, 2026',
              status: 'Processing',
              amount: '-₹200.00',
              type: TransactionType.processing,
              category: TransactionCategory.withdrawal,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rental Payout - Clean Code'), findsOneWidget);
      expect(find.text('Bank Withdrawal'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Processing'));
      await tester.pumpAndSettle();
      expect(find.text('Rental Payout - Clean Code'), findsNothing);
      expect(find.text('Bank Withdrawal'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Clean');
      await tester.pumpAndSettle();
      expect(find.text('Rental Payout - Clean Code'), findsOneWidget);
      expect(find.text('Bank Withdrawal'), findsNothing);

      await tester.tap(find.text('Rental Payout - Clean Code'));
      await tester.pumpAndSettle();
      expect(find.text('TXN-101'), findsOneWidget);
      expect(find.text('Book Rental'), findsOneWidget);
    });

    testWidgets('renders long reference ID, Download Invoice, and copy button on compact viewport',
        (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map?)?['text']?.toString();
        }
        return null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final repo = _DelayedTxRepo();
      await tester.pumpWidget(_buildApp(repo));
      repo.completer.complete(
        const WalletFeedData(
          availableBalance: 19,
          pendingPayouts: 0,
          totalEarned: 19,
          transactions: [
            WalletTransactionItem(
              id: 'ORD-20261220-B2E8DA',
              title: 'Abdul Kalam',
              date: '20 Dec 2026',
              status: 'Confirmed',
              amount: '+₹19.00',
              type: TransactionType.credit,
              category: TransactionCategory.other,
              invoiceOrderId: 1162,
              isSellerInvoice: true,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Abdul Kalam'));
      await tester.pumpAndSettle();

      expect(find.text('ORD-20261220-B2E8DA'), findsOneWidget);
      expect(find.text('Download Invoice'), findsOneWidget);
      expect(find.byTooltip('Copy reference ID'), findsOneWidget);

      await tester.tap(find.byTooltip('Copy reference ID'));
      await tester.pumpAndSettle();
      expect(copiedText, 'ORD-20261220-B2E8DA');
      expect(find.byTooltip('Copied'), findsOneWidget);

      // Flush the 2s reset timer cleanly.
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('shows EmptyView when no transactions match search',
        (tester) async {
      await tester.pumpWidget(_buildApp(MockWalletRepository(returnEmpty: true)));
      await tester.pumpAndSettle();

      expect(find.byType(EmptyView), findsOneWidget);
      expect(find.text('No Transactions Found'), findsOneWidget);
    });
  });
}
