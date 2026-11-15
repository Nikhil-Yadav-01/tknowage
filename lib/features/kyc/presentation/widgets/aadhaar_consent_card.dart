import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class AadhaarConsentCard extends StatelessWidget {
  final bool consent;
  final ValueChanged<bool?> onConsentChanged;

  const AadhaarConsentCard({
    super.key,
    required this.consent,
    required this.onConsentChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: consent,
            activeColor: colors.primary,
            onChanged: onConsentChanged,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Text(
                'I hereby give my voluntary consent to '
                'T9A to fetch my identity details from '
                'UIDAI for the purpose of account '
                'verification as per the Aadhaar Act.',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
