import 'package:flutter/material.dart';

import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_choice_chip.dart';
import '../../domain/models/checkout_coupon.dart';

/// Promo code entry + live quick chips from `GET /api/Coupon` for Checkout.
class CheckoutCouponSection extends StatelessWidget {
  final TextEditingController controller;
  final List<CheckoutCoupon> availableCoupons;
  final AppliedCouponResult? appliedCoupon;
  final bool isApplying;
  final ValueChanged<String> onApply;
  final VoidCallback onRemove;

  const CheckoutCouponSection({
    super.key,
    required this.controller,
    required this.availableCoupons,
    required this.appliedCoupon,
    required this.isApplying,
    required this.onApply,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant.withAlpha(90)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_offer_outlined, color: colors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                'Apply Coupon',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (appliedCoupon != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: colors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      appliedCoupon!.discountAmount > 0
                          ? '${appliedCoupon!.couponCode} applied (Saved ${AppFormatters.rupee(appliedCoupon!.discountAmount)})'
                          : '${appliedCoupon!.couponCode} applied',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onRemove,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                    enabled: !isApplying,
                    decoration: const InputDecoration(
                      hintText: 'Enter promo code',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: onApply,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed:
                        isApplying ? null : () => onApply(controller.text),
                    child: isApplying
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          )
                        : const Text('Apply'),
                  ),
                ),
              ],
            ),
          if (appliedCoupon == null && availableCoupons.isNotEmpty) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final coupon in availableCoupons) ...[
                    AppChoiceChip(
                      label: '${coupon.code} (${coupon.formattedBadge})',
                      selected: false,
                      onSelected: (_) {
                        if (!isApplying) {
                          controller.text = coupon.code;
                          onApply(coupon.code);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
