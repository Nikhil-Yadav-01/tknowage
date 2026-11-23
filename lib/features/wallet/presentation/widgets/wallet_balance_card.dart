import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletBalanceCard extends StatelessWidget {
  final double balance;
  final double pendingAmount;
  final VoidCallback onWithdrawTap;

  const WalletBalanceCard({
    super.key,
    required this.balance,
    this.pendingAmount = 45.00,
    required this.onWithdrawTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: appThemeColors.glassSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appThemeColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              AppFormatters.rupee(balance),
              style: TextStyle(
                color: colors.primary,
                fontSize: 39,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.schedule, color: colors.onSurfaceVariant, size: 16),
              const SizedBox(width: 5),
              Text(
                'Pending: ${AppFormatters.rupee(pendingAmount)}',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onWithdrawTap,
              icon: const Icon(Icons.account_balance_wallet_outlined, size: 19),
              label: const Text(
                'Withdraw',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
