import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';

/// Key-value metadata row inside verified order summary cards.
class OrderInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  final bool isHighlighted;

  const OrderInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isHighlighted ? colors.primary : colors.onSurface,
                fontSize: 13,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Book cover preview thumbnail that renders [imageUrl] when available and falls
/// back to a stylized spine card with [title] and [author].
class BookCoverThumbnail extends StatelessWidget {
  final String title;
  final String author;
  final double width;
  final double height;
  final String? imageUrl;

  const BookCoverThumbnail({
    super.key,
    required this.title,
    required this.author,
    this.width = 70,
    this.height = 95,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = imageUrl?.trim() ?? '';
    if (trimmedUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppCachedNetworkImage(
          imageUrl: trimmedUrl,
          width: width,
          height: height,
          fallbackBuilder: (_) => _FallbackBookCover(
            title: title,
            author: author,
            width: width,
            height: height,
          ),
        ),
      );
    }

    return _FallbackBookCover(
      title: title,
      author: author,
      width: width,
      height: height,
    );
  }
}

class _FallbackBookCover extends StatelessWidget {
  final String title;
  final String author;
  final double width;
  final double height;

  const _FallbackBookCover({
    required this.title,
    required this.author,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary,
            colors.primaryContainer,
          ],
        ),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 8, 6, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.auto_stories, color: colors.onPrimary, size: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onPrimary.withValues(alpha: 0.8),
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Pill badge displaying the current order/copy status.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = textColor ?? colors.primary;
    final bg = backgroundColor ?? fg.withValues(alpha: 0.14);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: fg, size: 13),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
