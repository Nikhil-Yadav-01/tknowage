import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';
import 'auth_gradient_button.dart';
import 'otp_field.dart';

class OtpVerificationCard extends StatelessWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(String value, int index) onOtpChanged;
  final void Function(int index, KeyEvent event) onBackspace;
  final int secondsRemaining;
  final String timerText;
  final VoidCallback onResend;
  final bool isVerifying;
  final VoidCallback onVerify;
  final VoidCallback? onChangeMobileNumber;

  const OtpVerificationCard({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.onOtpChanged,
    required this.onBackspace,
    required this.secondsRemaining,
    required this.timerText,
    required this.onResend,
    required this.isVerifying,
    required this.onVerify,
    this.onChangeMobileNumber,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;
    final bool canResend = secondsRemaining == 0;
    final int otpLength = controllers.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: themeColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0F00658E),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              const double spacing = 6;
              final double fieldWidth =
                  (constraints.maxWidth - ((otpLength - 1) * spacing)) /
                  otpLength;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  otpLength,
                  (index) => SizedBox(
                    width: fieldWidth.clamp(40, 52),
                    child: OtpField(
                      controller: controllers[index],
                      focusNode: focusNodes[index],
                      onChanged: (value) => onOtpChanged(value, index),
                      onKeyEvent: (event) => onBackspace(index, event),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: canResend ? onResend : null,
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(text: canResend ? '' : AppStrings.resendIn),
                  TextSpan(
                    text: canResend ? AppStrings.resendNow : timerText,
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      decoration: canResend
                          ? TextDecoration.underline
                          : TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AuthGradientButton(
            text: isVerifying ? AppStrings.verifying : AppStrings.verify,
            loading: isVerifying,
            onPressed: onVerify,
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onChangeMobileNumber,
            child: Text(
              AppStrings.changeMobileNumber,
              style: TextStyle(
                color: colors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
