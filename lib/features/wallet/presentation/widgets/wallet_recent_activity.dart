import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'wallet_models.dart';

class WalletRecentActivitySection extends StatelessWidget {
  final List<WalletTransaction> transactions;
  final VoidCallback onViewAllTap;

  const WalletRecentActivitySection({
    super.key,
    required this.transactions,
    required this.onViewAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Activity',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: onViewAllTap,
              child: Text('View All', style: TextStyle(color: colors.primary)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...transactions.map(
          (transaction) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WalletTransactionCard(transaction: transaction),
          ),
        ),
      ],
    );
  }
}

class WalletTransactionCard extends StatelessWidget {
  final WalletTransaction transaction;

  const WalletTransactionCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool income = transaction.income;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant.withAlpha(75)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: income
                  ? colors.primary.withAlpha(24)
                  : colors.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              transaction.icon,
              color: income ? colors.primary : colors.onSurfaceVariant,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 2,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  transaction.subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            transaction.amount,
            style: TextStyle(
              color: income ? colors.primary : colors.onSurfaceVariant,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
