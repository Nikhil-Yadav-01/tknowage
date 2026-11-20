import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

import '../../domain/models/kyc_status_data.dart';

class KycHeroSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final KycReviewStatus? status;

  const KycHeroSection({
    super.key,
    this.title = 'Verify Your Identity',
    this.subtitle =
        'Help us keep the T9A community safe and secure for everyone.',
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isVerified = status == KycReviewStatus.verified;

    return Column(
      children: [
        Container(
          height: 108,
          width: 108,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (isVerified ? Colors.green : colors.primary)
                .withValues(alpha: 0.1),
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isVerified
                    ? [const Color(0xFF34D399), const Color(0xFF059669)]
                    : [colors.primaryContainer, colors.primary],
              ),
              boxShadow: [
                BoxShadow(
                  color: (isVerified
                          ? const Color(0x33059669)
                          : const Color(0x3300658E)),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              isVerified
                  ? Icons.check_circle_rounded
                  : Icons.verified_user_rounded,
              color: Colors.white,
              size: 52,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
