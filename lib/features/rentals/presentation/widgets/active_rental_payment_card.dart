import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import 'rental_section_card.dart';

class ActiveRentalPaymentCard extends StatelessWidget {
  final String rentalFee;
  final String securityDeposit;
  final String serviceCharge;
  final String totalPaid;

  const ActiveRentalPaymentCard({
    super.key,
    this.rentalFee = '\u00A314.00',
    this.securityDeposit = '\u00A325.00',
    this.serviceCharge = '\u00A31.50',
    this.totalPaid = '\u00A340.50',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RentalSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Summary',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          RentalPaymentRow(label: 'Rental Fee (14 days)', amount: rentalFee),
          const SizedBox(height: 18),
          RentalPaymentRow(
            label: 'Security Deposit (Refundable)',
            amount: securityDeposit,
          ),
          const SizedBox(height: 18),
          RentalPaymentRow(
            label: 'Platform Service Charge',
            amount: serviceCharge,
          ),
          const SizedBox(height: 20),
          Divider(
            color: colors.outlineVariant.withValues(alpha: 0.3),
            height: 1,
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Total Amount Paid',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                totalPaid,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RentalPaymentRow extends StatelessWidget {
  final String label;
  final String amount;

  const RentalPaymentRow({
    super.key,
    required this.label,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          amount,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
