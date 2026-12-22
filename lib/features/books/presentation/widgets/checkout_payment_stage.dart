import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../address/domain/models/saved_address.dart';
import '../../domain/models/checkout_coupon.dart';
import '../../domain/models/checkout_preview_summary.dart';
import 'checkout_coupon_section.dart';
import 'checkout_payment_mode_card.dart';

/// Stage 2 of the single-page Checkout flow: selected address recap,
/// promo coupons, payment method, delivery remarks, and live server totals.
class CheckoutPaymentStage extends StatelessWidget {
  final SavedAddress address;
  final String contactName;
  final String contactMobile;
  final VoidCallback onChangeAddress;
  final TextEditingController couponController;
  final List<CheckoutCoupon> availableCoupons;
  final AppliedCouponResult? appliedCoupon;
  final bool isApplyingCoupon;
  final ValueChanged<String> onApplyCoupon;
  final VoidCallback onRemoveCoupon;
  final int selectedModeId;
  final ValueChanged<int> onModeChanged;
  final TextEditingController remarksController;
  final String bookTitle;
  final bool isRental;
  final double subtotal;
  final double discountAmount;
  final CheckoutPreviewSummary? preview;
  final bool isLoadingPreview;
  final String? previewError;

  const CheckoutPaymentStage({
    super.key,
    required this.address,
    required this.contactName,
    required this.contactMobile,
    required this.onChangeAddress,
    required this.couponController,
    required this.availableCoupons,
    required this.appliedCoupon,
    required this.isApplyingCoupon,
    required this.onApplyCoupon,
    required this.onRemoveCoupon,
    required this.selectedModeId,
    required this.onModeChanged,
    required this.remarksController,
    required this.bookTitle,
    required this.isRental,
    required this.subtotal,
    required this.discountAmount,
    required this.preview,
    required this.isLoadingPreview,
    required this.previewError,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final heading = address.primaryLine;
    final details = address.formattedDetails;
    final showDetails = details.isNotEmpty && details != heading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.outlineVariant.withAlpha(80)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, color: colors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivering To',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      heading,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    if (showDetails) ...[
                      const SizedBox(height: 2),
                      Text(
                        details,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '$contactName • $contactMobile',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onChangeAddress,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: colors.primary,
                ),
                child: const Text('Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CheckoutCouponSection(
          controller: couponController,
          availableCoupons: availableCoupons,
          appliedCoupon: appliedCoupon,
          isApplying: isApplyingCoupon,
          onApply: onApplyCoupon,
          onRemove: onRemoveCoupon,
        ),
        const SizedBox(height: 16),
        CheckoutPaymentModeCard(
          selectedModeId: selectedModeId,
          onModeChanged: onModeChanged,
          remarksController: remarksController,
          bookTitle: bookTitle,
          isRental: isRental,
          subtotal: subtotal,
          discountAmount: discountAmount,
          preview: preview,
          isLoadingPreview: isLoadingPreview,
          previewError: previewError,
        ),
      ],
    );
  }
}
