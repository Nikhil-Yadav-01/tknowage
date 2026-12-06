import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class KycSecurityFooter extends StatelessWidget {
  final VoidCallback onStartVerification;
  final VoidCallback onShowPrivacyPolicy;
  final int estimatedMinutes;
  final bool isGdprCompliant;
  final bool canStartVerification;
  final bool isVerified;
  final String? actionLabelOverride;

  const KycSecurityFooter({
    super.key,
    required this.onStartVerification,
    required this.onShowPrivacyPolicy,
    this.estimatedMinutes = 2,
    this.isGdprCompliant = true,
    this.canStartVerification = true,
    this.isVerified = false,
    this.actionLabelOverride,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final buttonText = actionLabelOverride ??
        (isVerified
            ? 'Identity Verified'
            : (!canStartVerification
                ? 'Verification Under Review'
                : 'Start Identity Verification'));

    final buttonIcon = isVerified
        ? Icons.verified_rounded
        : (!canStartVerification
            ? Icons.hourglass_top_rounded
            : Icons.arrow_forward_rounded);

    final buttonColors = isVerified
        ? [const Color(0xFF34D399), const Color(0xFF059669)]
        : [colors.primaryContainer, colors.primary];

    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.schedule_outlined,
                  color: colors.onSurfaceVariant,
                  size: 17,
                ),
                const SizedBox(width: 6),
                Text(
                  'Est. $estimatedMinutes mins',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (isGdprCompliant)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_person_outlined,
                    color: colors.onSurfaceVariant,
                    size: 17,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'GDPR Compliant',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 30),
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: buttonColors,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: isVerified
                    ? const Color(0x33059669)
                    : const Color(0x3300658E),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: canStartVerification ? onStartVerification : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        buttonText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      buttonIcon,
                      color: Colors.white,
                      size: 21,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            Text(
              'By starting, you agree to our',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
            ),
            TextButton(
              onPressed: onShowPrivacyPolicy,
              child: Text(
                'Privacy Policy and identity processing terms',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
