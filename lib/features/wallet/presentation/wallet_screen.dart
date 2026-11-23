import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import 'providers/wallet_controller.dart';
import 'widgets/earnings_chart_section.dart';
import 'widgets/wallet_action_sheets.dart';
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
  bool _isWithdrawing = false;
  bool _isAddingMoney = false;

  void _showMessage(String message) {
    context.showInfoSnackBar(message);
  }

  Future<void> _withdrawFunds(String availableBalance) async {
    if (_isWithdrawing) return;

    setState(() {
      _isWithdrawing = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    setState(() {
      _isWithdrawing = false;
    });

    showWalletWithdrawSheet(
      context,
      availableBalance: availableBalance,
      onConfirm: (amount) async {
        final parsed = double.tryParse(amount) ?? 0.0;
        await ref
            .read(walletControllerProvider.notifier)
            .withdrawFunds(parsed);
        _showMessage('₹$amount withdrawal request submitted');
      },
    );
  }

  Future<void> _addMoney() async {
    if (_isAddingMoney) return;

    setState(() {
      _isAddingMoney = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    setState(() {
      _isAddingMoney = false;
    });

    showWalletAddMoneySheet(
      context,
      onContinue: (amount) async {
        final parsed = double.tryParse(amount) ?? 0.0;
        await ref.read(walletControllerProvider.notifier).addMoney(parsed);
        _showMessage('₹$amount added to wallet');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final walletState = ref.watch(walletControllerProvider);

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Wallet & Payouts',
      actions: [
        IconButton(
          tooltip: 'Payout Methods',
          onPressed: () => AppNavigator.toPayoutMethods(context),
          icon: Icon(
            Icons.account_balance_rounded,
            color: colors.onSurfaceVariant,
          ),
        ),
        IconButton(
          tooltip: 'Help',
          onPressed: () {
            _showMessage('Wallet help');
          },
          icon: Icon(
            Icons.help_outline_rounded,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: () => AppNavigator.toProfile(context),
          borderRadius: BorderRadius.circular(21),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.primaryContainer, width: 2),
            ),
            child: ClipOval(
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuAlc5no8RCtBF8ZhBdUVvsPzYHsv99F9-ZnUE9dREsoW1mCyIwlVbYzEQ0QlxmQ_5jzsMrK9dCdQgFTrJeOChDKjXF6izLRfCoSzxBXbQFDoVwneqrhCtT1WRwQK3rc-sAAOU4yfJ5o1COvCZ0SPQpmREqJaH20DqB0nia4uSnmBKvflpU5scOOOVlMNvOyunGKmAeOwPNRG-H0iJ_tRiXYKFzf9hsM0cozJpKJumRqHbH4noeRZfNFUA',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return ColoredBox(
                    color: colors.surfaceContainer,
                    child: Icon(Icons.person_rounded, color: colors.primary),
                  );
                },
              ),
            ),
          ),
        ),
      ],
      maxWidth: 900,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      onRefresh: () => ref.read(walletControllerProvider.notifier).refresh(),
      body: AsyncStateView<WalletFeedData>(
        value: walletState,
        loading: const WalletLoadingSkeleton(),
        onRetry: () => ref.read(walletControllerProvider.notifier).refresh(),
        emptyChecker: (feed) => feed.isEmpty,
        builder: (feed) {
          final screenTransactions =
              feed.transactions.map((t) => t.toScreenTransaction()).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WalletSummaryCard(
                balance: feed.formattedBalance,
                isWithdrawing: _isWithdrawing,
                isAddingMoney: _isAddingMoney,
                onWithdraw: () => _withdrawFunds(feed.formattedBalance),
                onAddMoney: _addMoney,
              ),
              const SizedBox(height: 24),
              WalletQuickStatsSection(
                pendingPayouts: feed.formattedPendingPayouts,
                totalEarned: feed.formattedTotalEarned,
                monthlyRevenue: feed.formattedMonthlyRevenue,
              ),
              const SizedBox(height: 24),
              EarningsChartSection(points: feed.earningsPoints),
              const SizedBox(height: 28),
              WalletTransactionHistorySection(
                transactions: screenTransactions,
                onViewAll: () => _showMessage('Showing all transactions'),
                onTransactionTap: (tx) => _showMessage(tx.title),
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

