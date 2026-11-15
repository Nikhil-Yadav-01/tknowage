import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class KycStepProgress extends StatelessWidget {
  final int currentStep;
  final String step1Label;
  final String step2Label;

  const KycStepProgress({
    super.key,
    this.currentStep = 1,
    this.step1Label = 'Details',
    this.step2Label = 'Review',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        _step(context, '1', step1Label, currentStep >= 1),
        Expanded(
          child: Container(
            height: 1,
            color: colors.outlineVariant,
            margin: const EdgeInsets.symmetric(horizontal: 16),
          ),
        ),
        _step(context, '2', step2Label, currentStep >= 2),
      ],
    );
  }

  Widget _step(
    BuildContext context,
    String number,
    String caption,
    bool active,
  ) {
    final colors = context.colors;

    return Column(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: active
              ? colors.primary
              : colors.surfaceContainerHighest,
          child: Text(
            number,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: active ? Colors.white : colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          caption,
          style: TextStyle(
            color: active ? colors.primary : colors.onSurfaceVariant,
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
