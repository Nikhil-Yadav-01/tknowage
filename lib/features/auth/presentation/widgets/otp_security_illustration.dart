import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

class OtpSecurityIllustration extends StatelessWidget {
  const OtpSecurityIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      height: 128,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [colors.primary.withAlpha(50), colors.primary.withAlpha(0)],
        ),
      ),
      child: Icon(
        Icons.safety_check_outlined,
        color: colors.primary.withAlpha(40),
        size: 112,
      ),
    );
  }
}
