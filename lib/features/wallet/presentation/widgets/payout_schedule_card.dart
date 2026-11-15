import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'bank_setup_widgets.dart';

class PayoutScheduleCard extends StatelessWidget {
  const PayoutScheduleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;

    return Column(
      children: [
        BankSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payout Schedule',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 13),
              Text(
                'NEXT PAYOUT',
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 5),
              Text(
                'Not available',
                style: TextStyle(
                  fontSize: 20,
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Payout schedule will appear '
                'when connected to your account.',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: appThemeColors.accentInfoBanner,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Secure Payouts',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: appThemeColors.accentInfoText,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Add and verify payout methods '
                'using your secure payment provider.',
                style: TextStyle(
                  fontSize: 12,
                  color: appThemeColors.accentInfoText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
