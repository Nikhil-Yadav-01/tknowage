import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class KycBenefitsCard extends StatelessWidget {
  const KycBenefitsCard({super.key});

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
            children: [
              Expanded(
                child: _benefitItem(
                  context,
                  Icons.groups_rounded,
                  'Trusted Community',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _benefitItem(
                  context,
                  Icons.lock_rounded,
                  'Data Protection',
                ),
              ),
            ],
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
