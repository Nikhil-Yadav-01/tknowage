import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';

class AuthBranding extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthBranding({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = colors.primary;
    final bodyText = colors.onSurfaceVariant;
    final isDark = context.theme.brightness == Brightness.dark;

    return Column(
      children: [
        Transform.rotate(
          angle: 0.05,
          child: Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primaryContainer, primary],
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black38 : const Color(0x3300658E),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Text(
              AppStrings.appName,
              style: TextStyle(
                color: colors.onPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primary,
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 290,
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: bodyText, fontSize: 16, height: 1.5),
          ),
        ),
      ],
    );
  }
}
