import 'package:flutter/material.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'widgets/earnings_chart_section.dart';
import 'widgets/wallet_balance_card.dart';
import 'widgets/wallet_bottom_nav.dart';
import 'widgets/wallet_models.dart';
import 'widgets/wallet_recent_activity.dart';
import 'widgets/wallet_security_card.dart';
import 'widgets/wallet_statistics_section.dart';
import 'widgets/withdraw_funds_sheet.dart';

class WalletPayoutsScreen extends StatefulWidget {
  const WalletPayoutsScreen({super.key});

  @override
  State<WalletPayoutsScreen> createState() => _WalletPayoutsScreenState();
}

class _WalletPayoutsScreenState extends State<WalletPayoutsScreen> {
  static const double balance = 1284.50;

  final List<WalletTransaction> transactions = const [
    WalletTransaction(
      title: 'Rental Income: Atomic Habits',
      subtitle: 'Oct 24, 2023 \u2022 14 days',
      amount: '+\$12.40',
      income: true,
      icon: Icons.menu_book_rounded,
    ),
    WalletTransaction(
      title: 'Payout to Bank Account',
      subtitle: 'Oct 22, 2023 \u2022 Ref: #8291',
      amount: '-\$450.00',
      income: false,
      icon: Icons.account_balance_rounded,
    ),
    WalletTransaction(
      title: 'Rental Income: Dune',
      subtitle: 'Oct 20, 2023 \u2022 7 days',
      amount: '+\$8.50',
      income: true,
      icon: Icons.menu_book_rounded,
    ),
    WalletTransaction(
      title: 'Rental Income: Sapiens',
      subtitle: 'Oct 18, 2023 \u2022 30 days',
      amount: '+\$22.00',
      income: true,
      icon: Icons.menu_book_rounded,
    ),
  ];

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _openWithdrawSheet() {
    showWithdrawFundsSheet(
      context: context,
      balance: balance,
      onAmountValidated: (amount) {
        _showMessage('Amount validated. Payout API is not connected.');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Wallet & Payouts',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CircleAvatar(
            radius: 19,
            backgroundColor: colors.secondaryContainer,
            child: Icon(Icons.person, color: colors.primary),
          ),
        ),
      ],
      maxWidth: 850,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      bottomNavigationBar: WalletBottomNav(
        onTabSelected: (index) {
          if (index == 3) {
            AppNavigator.maybePop(context);
          } else if (index != 2) {
            const tabNames = ['Home', 'Market', 'Wallet', 'Profile'];
            _showMessage('${tabNames[index]} navigation not connected');
          }
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WalletBalanceCard(
            balance: balance,
            onWithdrawTap: _openWithdrawSheet,
          ),
          const SizedBox(height: 20),
          const WalletStatisticsSection(),
          const SizedBox(height: 20),
          const EarningsChartSection(),
          const SizedBox(height: 26),
          WalletRecentActivitySection(
            transactions: transactions,
            onSeeAllTap: () =>
                _showMessage('All transactions API not connected'),
          ),
          const SizedBox(height: 26),
          const WalletSecurityCard(),
        ],
      ),
    );
  }
}
