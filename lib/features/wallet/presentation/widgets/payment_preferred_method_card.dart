import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'bank_setup_widgets.dart';

class PaymentPreferredMethodCard extends StatelessWidget {
  final bool preferUpi;
  final ValueChanged<bool> onChanged;

  const PaymentPreferredMethodCard({
    super.key,
    required this.preferUpi,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BankSection(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferred Payout Method',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Choose your default settlement account',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            preferUpi ? 'UPI' : 'Bank',
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Switch(
            value: preferUpi,
            onChanged: onChanged,
            activeThumbColor: colors.primary,
          ),
        ],
      ),
    );
  }
}
