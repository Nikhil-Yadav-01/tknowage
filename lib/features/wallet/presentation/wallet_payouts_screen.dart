import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'providers/wallet_payouts_controller.dart';
import 'widgets/earnings_chart_section.dart';
import 'widgets/wallet_balance_card.dart';
import 'widgets/wallet_bottom_nav.dart';
import 'widgets/wallet_models.dart';
import 'widgets/wallet_payouts_loading_skeleton.dart';
import 'widgets/wallet_recent_activity.dart';
import 'widgets/wallet_security_card.dart';
import 'widgets/wallet_statistics_section.dart';
import 'widgets/withdraw_funds_sheet.dart';

export 'providers/wallet_payouts_controller.dart';

class WalletPayoutsScreen extends ConsumerWidget {
  const WalletPayoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final asyncPayouts = ref.watch(walletPayoutsControllerProvider);

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Wallet & Payouts',
      hasOwnScroll: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            onTap: () => AppNavigator.toProfile(context),
            borderRadius: BorderRadius.circular(19),
            child: CircleAvatar(
              radius: 19,
              backgroundColor: colors.secondaryContainer,
              child: Icon(Icons.person, color: colors.primary),
            ),
          ),
        ),
      ],
      maxWidth: 850,
      bottomNavigationBar: WalletBottomNav(
        onTabSelected: (index) {
          switch (index) {
            case 0:
              AppNavigator.toHome(context);
              break;
            case 1:
              AppNavigator.toExplore(context);
              break;
            case 2:
              // Already on wallet
              break;
            case 3:
              AppNavigator.toProfile(context);
              break;
          }
        },
      ),
      body: AsyncStateView<WalletPayoutsData>(
        value: asyncPayouts,
        loading: const WalletPayoutsLoadingSkeleton(),
        onRetry: () =>
            ref.read(walletPayoutsControllerProvider.notifier).refresh(),
        emptyChecker: (data) => data.isEmpty,
        builder: (data) {
          final transactions =
              data.transactions.map((t) => t.toLegacyTransaction()).toList();

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(walletPayoutsControllerProvider.notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 850),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WalletBalanceCard(
                        balance: data.balance,
                        onWithdrawTap: () {
                          showWithdrawFundsSheet(
                            context: context,
                            balance: data.balance,
                            onAmountValidated: (amount) async {
                              await ref
                                  .read(walletPayoutsControllerProvider.notifier)
                                  .requestPayout(amount);
                              if (!context.mounted) return;
                              context.showSuccessSnackBar(
                                'Withdrawal request of \$$amount submitted successfully',
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      const WalletStatisticsSection(),
                      const SizedBox(height: 20),
                      const EarningsChartSection(),
                      const SizedBox(height: 26),
                      WalletRecentActivitySection(
                        transactions: transactions,
                        onSeeAllTap: () =>
                            context.showInfoSnackBar('Showing all transactions'),
                      ),
                      const SizedBox(height: 26),
                      const WalletSecurityCard(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
