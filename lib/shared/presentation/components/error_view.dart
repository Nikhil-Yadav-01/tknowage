import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/app_spacing.dart';
import '../../../core/utils/context_extensions.dart';
import 'custom_button.dart';

class ErrorView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String? imagePath;
  final bool showOfflineButton;
  final VoidCallback? onOfflineBooks;
  final String secondaryActionText;

  const ErrorView({
    super.key,
    this.title = 'You are currently offline',
    required this.message,
    this.onRetry,
    this.imagePath = AppAssets.offlineError,
    this.showOfflineButton = true,
    this.onOfflineBooks,
    this.secondaryActionText = 'Read Downloaded Books',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasScrollable = Scrollable.maybeOf(context) != null;

    final content = Center(
      child: Padding(
        padding: AppPadding.p24,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (imagePath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    imagePath!,
                    width: 220,
                    height: 200,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.wifi_off_rounded,
                        size: 64,
                        color: colors.error,
                      );
                    },
                  ),
                )
              else
                Icon(
                  Icons.error_outline_rounded,
                  size: 64,
                  color: colors.error,
                ),
              AppGap.h20,
              Text(
                title,
                style: AppTypography.headlineMedium.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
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
                CustomButton(
                  text: 'Try Again',
                  width: 170,
                  onPressed: onRetry,
                ),
              ],
              if (showOfflineButton) ...[
                AppGap.h12,
                OutlinedButton.icon(
                  onPressed: onOfflineBooks ??
                      () => AppNavigator.toOfflineBooks(context),
                  icon: const Icon(Icons.download_done_rounded, size: 18),
                  label: Text(
                    secondaryActionText,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.primary.withAlpha(140)),
                    minimumSize: const Size(170, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (hasScrollable) {
      return content;
    }

    return SingleChildScrollView(child: content);
  }
}
