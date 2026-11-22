import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/design/app_spacing.dart';
import '../../../core/utils/context_extensions.dart';

class EmptyView extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? imagePath;
  final Widget? action;

  const EmptyView({
    super.key,
    this.title = 'Your Bookshelf is Waiting',
    this.message = 'There are no items here yet. Pull to refresh or explore new collections.',
    this.icon = Icons.inbox_outlined,
    this.imagePath = AppAssets.emptyShelf,
    this.action,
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
                        icon,
                        size: 64,
                        color: colors.onSurfaceVariant,
                      );
                    },
                  ),
                )
              else
                Icon(icon, size: 64, color: colors.onSurfaceVariant),
              AppGap.h20,
              Text(
                title,
                style: AppTypography.headlineSmall.copyWith(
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
              if (action != null) ...[AppGap.h24, action!],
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
