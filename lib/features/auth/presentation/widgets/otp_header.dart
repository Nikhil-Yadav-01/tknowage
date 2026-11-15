import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';
import 'header_icon_button.dart';

class OtpHeader extends StatelessWidget {
  final VoidCallback onBack;

  const OtpHeader({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor.withAlpha(200),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0F00658E),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          HeaderIconButton(icon: Icons.arrow_back_rounded, onPressed: onBack),
          Expanded(
            child: Text(
              AppStrings.appName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}
