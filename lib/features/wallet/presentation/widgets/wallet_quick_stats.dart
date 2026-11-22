import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletQuickStatsSection extends StatelessWidget {
  final String pendingPayouts;
  final String totalEarned;
  final String? monthlyRevenue;

  const WalletQuickStatsSection({
    super.key,
    this.pendingPayouts = '₹450.00',
    this.totalEarned = '₹12,890.00',
    this.monthlyRevenue,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cards = [
          WalletQuickStatCard(
            icon: Icons.schedule_rounded,
            title: 'Pending Payouts',
            amount: pendingPayouts,
          ),
          WalletQuickStatCard(
            icon: Icons.trending_up_rounded,
            title: 'Total Earned',
            amount: totalEarned,
          ),
          if (monthlyRevenue != null)
            WalletQuickStatCard(
              icon: Icons.calendar_today_rounded,
              title: 'Monthly Revenue',
              amount: monthlyRevenue!,
            ),
        ];

        if (constraints.maxWidth < 600) {
          if (monthlyRevenue == null) {
            return Row(
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 14),
                Expanded(child: cards[1]),
              ],
            );
          }
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 12),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: cards[2]),
            ],
          );
        }

        return Row(
          children: cards
              .map((c) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: c == cards.last ? 0 : 14,
                      ),
                      child: c,
                    ),
                  ))
              .toList(),
        );
      },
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
