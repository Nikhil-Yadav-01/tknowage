import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

/// Compact 2-step progress indicator rendered at the top of `BookCheckoutScreen`.
class CheckoutStepIndicator extends StatelessWidget {
  final int currentStep; // 0 = Address, 1 = Summary & Pay

  const CheckoutStepIndicator({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final step2Reached = currentStep >= 1;

    return Row(
      children: [
        _StepBadge(
          stepNumber: '1',
          label: 'Address',
          isActive: currentStep == 0,
          isCompleted: currentStep > 0,
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: step2Reached
                ? colors.primary
                : colors.outlineVariant.withAlpha(110),
          ),
        ),
        _StepBadge(
          stepNumber: '2',
          label: 'Summary & Pay',
          isActive: currentStep == 1,
          isCompleted: false,
        ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  final String stepNumber;
  final String label;
  final bool isActive;
  final bool isCompleted;

  const _StepBadge({
    required this.stepNumber,
    required this.label,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final highlighted = isActive || isCompleted;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: highlighted
                ? colors.primary
                : colors.surfaceContainerHighest,
          ),
          child: isCompleted
              ? Icon(Icons.check_rounded, size: 15, color: colors.onPrimary)
              : Text(
                  stepNumber,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: highlighted
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            color: highlighted ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
