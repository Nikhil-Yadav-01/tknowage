import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import 'rental_section_card.dart';

class PastRentalPaymentSummary extends StatelessWidget {
  final String rentalFee;
  final String securityDeposit;
  final String refundedDeposit;
  final String totalPaid;

  const PastRentalPaymentSummary({
    super.key,
    required this.rentalFee,
    required this.securityDeposit,
    required this.refundedDeposit,
    required this.totalPaid,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RentalSectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PAYMENT SUMMARY',
            style: TextStyle(
              color: colors.outline,
              fontSize: 11,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          PastRentalPaymentRow(title: 'Rental Fee (14 Days)', value: rentalFee),
          const SizedBox(height: 13),
          PastRentalPaymentRow(
            title: 'Security Deposit',
            value: securityDeposit,
          ),
          const SizedBox(height: 13),
          PastRentalPaymentRow(
            title: 'Refunded Deposit',
            value: refundedDeposit,
            success: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Divider(
              height: 1,
              color: colors.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          PastRentalPaymentRow(
            title: 'Total Paid',
            value: totalPaid,
            total: true,
          ),
        ],
      ),
    );
  }
}

class PastRentalPaymentRow extends StatelessWidget {
  final String title;
  final String value;
  final bool success;
  final bool total;

  const PastRentalPaymentRow({
    super.key,
    required this.title,
    required this.value,
    this.success = false,
    this.total = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final Color textColor = success
        ? const Color(0xFF15803D)
        : total
        ? colors.onSurface
        : colors.onSurfaceVariant;

    final Color valueColor = success
        ? const Color(0xFF15803D)
        : total
        ? colors.primary
        : colors.onSurface;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: total ? 20 : 14,
              fontWeight: total
                  ? FontWeight.w700
                  : success
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: total ? 22 : 14,
            fontWeight: total ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
