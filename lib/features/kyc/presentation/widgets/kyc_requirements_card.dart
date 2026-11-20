import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

import '../../domain/models/kyc_status_data.dart';

class KycRequirementsCard extends StatelessWidget {
  final List<KycRequirementItem>? requirements;

  const KycRequirementsCard({super.key, this.requirements});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;

    final defaultRequirements = const [
      KycRequirementItem(
        id: 'secure-renting',
        title: 'Secure Renting & Listing',
        description:
            'Prevent fraud and ensure all transactions are legally protected.',
      ),
      KycRequirementItem(
        id: 'guaranteed-payouts',
        title: 'Fast & Guaranteed Payouts',
        description:
            'KYC verification is essential for smooth financial withdrawals.',
      ),
    ];

    final displayItems = requirements ?? defaultRequirements;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: appThemeColors.glassSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appThemeColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.help_outline_rounded, color: colors.primary, size: 21),
              const SizedBox(width: 9),
              Text(
                'Why is this required?',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...displayItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == displayItems.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: _informationRow(
                context,
                item.id == 'secure-renting'
                    ? Icons.real_estate_agent_outlined
                    : Icons.payments_outlined,
                item.title,
                item.description,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _informationRow(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 23, color: colors.secondary),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
