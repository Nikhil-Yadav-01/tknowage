import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import 'providers/wallet_controller.dart';
import 'widgets/earnings_chart_section.dart';
import 'widgets/transaction_details_sheet.dart';
import 'widgets/wallet_loading_skeleton.dart';
import 'widgets/wallet_models.dart';
import 'widgets/wallet_quick_stats.dart';
import 'widgets/wallet_security_card.dart';
import 'widgets/wallet_summary_card.dart';
import 'widgets/wallet_transaction_history.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    final walletState = ref.watch(walletControllerProvider);

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      showHeader: false,
      maxWidth: 900,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      onRefresh: () => ref.read(walletControllerProvider.notifier).refresh(),
      body: AsyncStateView<WalletFeedData>(
        value: walletState,
        loading: const WalletLoadingSkeleton(),
        onRetry: () => ref.read(walletControllerProvider.notifier).refresh(),
        // Allow initial ₹0.00 balances and empty transactions to render the dashboard instead of EmptyView.
        // emptyChecker: (feed) => feed.isEmpty,
        builder: (feed) {
          final screenTransactions =
              feed.transactions.map((t) => t.toScreenTransaction()).toList();
          final gstSubtitle = feed.gstAmount > 0
              ? 'Before GST: ${feed.formattedRevenueBeforeGst} • GST: ${feed.formattedGstAmount}'
              : null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WalletSummaryCard(
                title: 'Total Revenue',
                balance: feed.formattedBalance,
                subtitle: gstSubtitle,
              ),
              const SizedBox(height: 24),
              WalletQuickStatsSection(
                stats: [
                  WalletQuickStatData(
                    icon: Icons.calendar_today_rounded,
                    title: 'This Month',
                    amount: feed.formattedMonthlyRevenue,
                  ),
                  WalletQuickStatData(
                    icon: Icons.receipt_long_rounded,
                    title: 'Transactions',
                    amount: '${feed.totalTransactions}',
                    subtitle: feed.transactionsBreakdownLabel,
                  ),
                  WalletQuickStatData(
                    icon: Icons.sell_outlined,
                    title: 'Books Sold',
                    amount: '${feed.booksSold}',
                    subtitle: '${feed.formattedSalesRevenue} sales',
                  ),
                  WalletQuickStatData(
                    icon: Icons.auto_stories_outlined,
                    title: 'Books Rented',
                    amount: '${feed.booksRented}',
                    subtitle: '${feed.formattedRentalRevenue} rentals',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              EarningsChartSection(
                points: feed.earningsPoints,
                periodLabel: feed.earningsTrendSubtitle,
              ),
              const SizedBox(height: 28),
              WalletTransactionHistorySection(
                transactions: screenTransactions,
                previewLimit: 5,
                onViewAll: () => AppNavigator.toWalletTransactions(context),
                onTransactionTap: (tx) =>
                    showTransactionDetailsSheet(context, tx),
              ),
              const SizedBox(height: 28),
              const WalletSecurityCard(),
            ],
          );
        },
      ),
    );
  }
}

