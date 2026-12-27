import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletQuickStatData {
  final IconData icon;
  final String title;
  final String amount;
  final String? subtitle;

  const WalletQuickStatData({
    required this.icon,
    required this.title,
    required this.amount,
    this.subtitle,
  });
}

class WalletQuickStatsSection extends StatelessWidget {
  final List<WalletQuickStatData> stats;

  const WalletQuickStatsSection({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    final cards = stats
        .map(
          (s) => WalletQuickStatCard(
            icon: s.icon,
            title: s.title,
            amount: s.amount,
            subtitle: s.subtitle,
          ),
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          final rows = <Widget>[];
          for (int i = 0; i < cards.length; i += 2) {
            final hasSecond = i + 1 < cards.length;
            rows.add(
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cards[i]),
                    if (hasSecond) ...[
                      const SizedBox(width: 12),
                      Expanded(child: cards[i + 1]),
                    ],
                  ],
                ),
              ),
            );
            if (i + 2 < cards.length) {
              rows.add(const SizedBox(height: 12));
            }
          }
          return Column(children: rows);
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i != cards.length - 1) const SizedBox(width: 14),
              ],
            ],
          ),
        );
      },
    );
  }
}

class WalletQuickStatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String amount;
  final String? subtitle;

  const WalletQuickStatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.amount,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: colors.primary, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 10,
                    letterSpacing: 0.7,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
