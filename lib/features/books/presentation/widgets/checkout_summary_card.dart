import 'package:flutter/material.dart';

import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/checkout_preview_summary.dart';

/// Displays the live server-calculated checkout breakdown (Subtotal, Delivery,
/// Platform Fee, GST, Security Deposit, Coupon Discount, and Total Payable).
class CheckoutSummaryCard extends StatelessWidget {
  final String bookTitle;
  final bool isRental;
  final double fallbackSubtotal;
  final double discountAmount;
  final CheckoutPreviewSummary? preview;
  final bool isLoading;
  final String? errorMessage;

  const CheckoutSummaryCard({
    super.key,
    required this.bookTitle,
    required this.isRental,
    required this.fallbackSubtotal,
    required this.discountAmount,
    this.preview,
    this.isLoading = false,
    this.errorMessage,
  });

  double get _subTotal =>
      (preview != null && preview!.subTotal > 0)
          ? preview!.subTotal
          : fallbackSubtotal;

  double get _baseGrandTotal =>
      (preview != null && preview!.grandTotal > 0)
          ? preview!.grandTotal
          : fallbackSubtotal;

  double get _effectiveDiscount {
    final serverDiscount = preview?.discount ?? 0.0;
    return discountAmount > 0 ? discountAmount : serverDiscount;
  }

  double get payableTotal =>
      (_baseGrandTotal - _effectiveDiscount).clamp(0.0, double.infinity);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final p = preview;

    return Card(
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant.withAlpha(80)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  isRental
                      ? Icons.access_time_rounded
                      : Icons.shopping_bag_outlined,
                  color: colors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bookTitle,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        isRental ? 'Book Rental' : 'Book Purchase',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  AppFormatters.rupee(_subTotal),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (isLoading) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(minHeight: 2),
            ],
            if (p != null) ...[
              const SizedBox(height: 10),
              _SummaryRow(
                label: 'Delivery Charge',
                subtitle: p.deliveryMessage,
                value: p.isFreeDelivery || p.deliveryCharge <= 0
                    ? 'FREE'
                    : AppFormatters.rupee(p.deliveryCharge),
                highlight: p.isFreeDelivery || p.deliveryCharge <= 0,
              ),
              if (p.platformFee > 0) ...[
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'Platform Fee',
                  value: AppFormatters.rupee(p.platformFee),
                ),
              ],
              if (p.gstAmount > 0) ...[
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'GST',
                  value: AppFormatters.rupee(p.gstAmount),
                ),
              ],
              if (p.securityMoney > 0) ...[
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'Security Deposit',
                  value: AppFormatters.rupee(p.securityMoney),
                ),
              ],
              if (!p.isDeliveryAvailable) ...[
                const SizedBox(height: 8),
                Text(
                  p.deliveryMessage ??
                      'Delivery is not available for the selected address.',
                  style: TextStyle(
                    color: colors.error,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
            if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                style: TextStyle(color: colors.error, fontSize: 12),
              ),
            ],
            if (_effectiveDiscount > 0) ...[
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Coupon Discount',
                value: '-${AppFormatters.rupee(_effectiveDiscount)}',
                highlight: true,
              ),
            ],
            Divider(color: colors.outlineVariant, height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Payable',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  AppFormatters.rupee(payableTotal),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final String value;
  final bool highlight;

  const _SummaryRow({
    required this.label,
    this.subtitle,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: highlight ? colors.primary : colors.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            color: highlight ? colors.primary : colors.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
