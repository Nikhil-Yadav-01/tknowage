import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

import '../../domain/models/kyc_status_data.dart';

class KycBenefitsCard extends StatelessWidget {
  final List<KycBenefitItem>? benefits;

  const KycBenefitsCard({super.key, this.benefits});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;

    final defaultBenefits = const [
      KycBenefitItem(
        id: 'trusted-community',
        title: 'Trusted Community',
      ),
      KycBenefitItem(
        id: 'data-protection',
        title: 'Data Protection',
      ),
    ];

    final displayItems = benefits ?? defaultBenefits;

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
              Icon(Icons.star_border_rounded, color: colors.primary, size: 21),
              const SizedBox(width: 9),
              Text(
                'Member Benefits',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: displayItems.map((item) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: _benefitItem(
                    context,
                    item.id == 'trusted-community'
                        ? Icons.groups_rounded
                        : Icons.lock_rounded,
                    item.title,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _benefitItem(BuildContext context, IconData icon, String title) {
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(minHeight: 96),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.secondary.withAlpha(13),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.secondary.withAlpha(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: colors.secondary),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
