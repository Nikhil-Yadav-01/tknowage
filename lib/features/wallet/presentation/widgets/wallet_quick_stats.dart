import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletQuickStatsSection extends StatelessWidget {
  final String pendingPayouts;
  final String totalEarned;

  const WalletQuickStatsSection({
    super.key,
    this.pendingPayouts = '₹450.00',
    this.totalEarned = '₹12,890.00',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: WalletQuickStatCard(
            icon: Icons.schedule_rounded,
            title: 'Pending Payouts',
            amount: pendingPayouts,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: WalletQuickStatCard(
            icon: Icons.trending_up_rounded,
            title: 'Total Earned',
            amount: totalEarned,
          ),
        ),
      ],
    );
  }
}

class WalletQuickStatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String amount;

  const WalletQuickStatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.onSurfaceVariant, size: 20),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 9,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
