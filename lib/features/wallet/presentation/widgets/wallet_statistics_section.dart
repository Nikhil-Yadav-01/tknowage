import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';

class WalletStatisticsSection extends StatelessWidget {
  final String monthEarnings;
  final String monthEarningsGrowth;
  final String totalBooksRented;
  final String activeRentalsLabel;

  const WalletStatisticsSection({
    super.key,
    this.monthEarnings = '${AppFormatters.rupeeSymbol}3,200',
    this.monthEarningsGrowth = '+12%',
    this.totalBooksRented = '42',
    this.activeRentalsLabel = 'active rentals',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: WalletStatCard(
            title: 'This Month Earnings',
            value: monthEarnings,
            footer: monthEarningsGrowth,
            icon: Icons.trending_up,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: WalletStatCard(
            title: 'Total Books Rented Out',
            value: totalBooksRented,
            footer: activeRentalsLabel,
            icon: Icons.menu_book_outlined,
          ),
        ),
      ],
    );
  }
}

class WalletStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String footer;
  final IconData icon;

  const WalletStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.footer,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(minHeight: 140),
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: colors.secondary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(icon, size: 15, color: colors.primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  footer,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
