import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'bank_setup_widgets.dart';

class PaymentBankStatusCard extends StatelessWidget {
  final String accountLast4;

  const PaymentBankStatusCard({super.key, required this.accountLast4});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BankSection(
      child: Column(
        children: [
          Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.verified_user_outlined,
              size: 65,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Bank Account Added',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Account ending in •••• $accountLast4 is ready for verification.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 15),
          Chip(
            avatar: Icon(
              Icons.schedule_outlined,
              color: colors.primary,
              size: 17,
            ),
            label: const Text('Verification Pending'),
            backgroundColor: colors.surfaceContainer,
          ),
          const SizedBox(height: 8),
          Text(
            'Bank account ownership verification '
            'has not been performed yet.',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
