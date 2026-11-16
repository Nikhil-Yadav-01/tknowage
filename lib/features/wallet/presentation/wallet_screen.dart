// lib/WalletScreen/screens/wallet_screen.dart

import 'package:flutter/material.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/tab_page_shell.dart';
import 'widgets/wallet_action_sheets.dart';
import 'widgets/wallet_models.dart';
import 'widgets/wallet_quick_stats.dart';
import 'widgets/wallet_summary_card.dart';
import 'widgets/wallet_transaction_history.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _isWithdrawing = false;
  bool _isAddingMoney = false;

  final List<WalletScreenTransaction> _transactions = const [
    WalletScreenTransaction(
      title: 'Rental Earnings - Atomic Habits',
      date: 'Oct 24, 2023',
      status: 'Completed',
      amount: '+₹120.00',
      icon: Icons.auto_stories_rounded,
      type: TransactionType.credit,
    ),
    WalletScreenTransaction(
      title: 'Withdrawal to HDFC Bank',
      date: 'Oct 22, 2023',
      status: 'Processing',
      amount: '-₹1,000.00',
      icon: Icons.account_balance_rounded,
      type: TransactionType.processing,
    ),
    WalletScreenTransaction(
      title: 'Security Deposit Refund',
      date: 'Oct 18, 2023',
      status: 'Completed',
      amount: '+₹500.00',
      icon: Icons.verified_user_outlined,
      type: TransactionType.credit,
    ),
    WalletScreenTransaction(
      title: 'Rental Earnings - Dune',
      date: 'Oct 15, 2023',
      status: 'Completed',
      amount: '+₹180.00',
      icon: Icons.auto_stories_rounded,
      type: TransactionType.credit,
    ),
  ];

  void _handleBack() {
    AppNavigator.maybePop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _withdrawFunds() async {
    if (_isWithdrawing) return;

    setState(() {
      _isWithdrawing = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    setState(() {
      _isWithdrawing = false;
    });

    showWalletWithdrawSheet(
      context,
      availableBalance: '₹2,450.00',
      onConfirm: (amount) =>
          _showMessage('₹$amount withdrawal request submitted'),
    );
  }

  Future<void> _addMoney() async {
    if (_isAddingMoney) return;

    setState(() {
      _isAddingMoney = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;

    setState(() {
      _isAddingMoney = false;
    });

    showWalletAddMoneySheet(
      context,
      onContinue: (amount) => _showMessage('₹$amount added to wallet'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return TabPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Wallet',
      leading: IconButton(
        onPressed: _handleBack,
        icon: Icon(Icons.arrow_back_rounded, color: colors.onSurfaceVariant),
      ),
      actions: [
        IconButton(
          onPressed: () {
            _showMessage('Wallet help');
          },
          icon: Icon(
            Icons.help_outline_rounded,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 4),
        Container(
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
      ],
      maxWidth: 900,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WalletSummaryCard(
            balance: '₹2,450.00',
            isWithdrawing: _isWithdrawing,
            isAddingMoney: _isAddingMoney,
            onWithdraw: _withdrawFunds,
            onAddMoney: _addMoney,
          ),
          const SizedBox(height: 26),
          const WalletQuickStatsSection(
            pendingPayouts: '₹450.00',
            totalEarned: '₹12,890.00',
          ),
          const SizedBox(height: 30),
          WalletTransactionHistorySection(
            transactions: _transactions,
            onViewAll: () => _showMessage('Showing all transactions'),
            onTransactionTap: (tx) => _showMessage(tx.title),
          ),
        ],
      ),
    );
  }
}
