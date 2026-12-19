import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/context_extensions.dart';
import 'wallet_models.dart';

class WalletTransactionHistorySection extends StatelessWidget {
  final List<WalletScreenTransaction> transactions;
  final VoidCallback onViewAll;
  final ValueChanged<WalletScreenTransaction> onTransactionTap;
  final int? previewLimit;

  const WalletTransactionHistorySection({
    super.key,
    required this.transactions,
    required this.onViewAll,
    required this.onTransactionTap,
    this.previewLimit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final visibleTransactions = (previewLimit != null &&
            transactions.length > previewLimit!)
        ? transactions.take(previewLimit!).toList()
        : transactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Transaction History',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (transactions.isNotEmpty)
              TextButton(
                onPressed: onViewAll,
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (visibleTransactions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No transactions yet',
                style: TextStyle(
                  color: colors.outline,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          )
        else
          ...List<Widget>.generate(visibleTransactions.length, (index) {
            final WalletScreenTransaction transaction =
                visibleTransactions[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == visibleTransactions.length - 1 ? 0 : 12,
              ),
              child: WalletTransactionHistoryCard(
                transaction: transaction,
                onTap: () => onTransactionTap(transaction),
              ),
            );
          }),
      ],
    );
  }
}

class WalletTransactionHistoryCard extends StatelessWidget {
  final WalletScreenTransaction transaction;
  final VoidCallback onTap;

  const WalletTransactionHistoryCard({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool completed = transaction.type == TransactionType.credit;

    final Color amountColor = completed ? AppColors.success : colors.onSurface;

    final Color statusColor = completed
        ? AppColors.success
        : colors.primaryContainer;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  transaction.icon,
                  color: completed ? colors.primary : colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 7,
                      runSpacing: 4,
                      children: [
                        Text(
                          transaction.date,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colors.outlineVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Text(
                          transaction.status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                transaction.amount,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: amountColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
