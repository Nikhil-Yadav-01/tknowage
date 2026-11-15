import 'package:flutter/material.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import 'custom_button.dart';

class ErrorView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const ErrorView({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: AppPadding.p24,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 64, color: colors.error),
            AppGap.h16,
            Text(
              title,
              style: AppTypography.headlineMedium.copyWith(
                color: colors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            AppGap.h8,
            Text(
              message,
              style: AppTypography.bodyMedium.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              AppGap.h24,
              CustomButton(text: 'Retry', width: 140, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
