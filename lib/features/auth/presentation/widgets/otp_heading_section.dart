import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';

class OtpHeadingSection extends StatelessWidget {
  final String maskedMobileNumber;

  const OtpHeadingSection({super.key, required this.maskedMobileNumber});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(30),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.verified_user_outlined,
            color: colors.primary,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          AppStrings.otpTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 16,
              height: 1.5,
            ),
            children: [
              const TextSpan(text: AppStrings.otpSubtitle),
              TextSpan(
                text: maskedMobileNumber,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
