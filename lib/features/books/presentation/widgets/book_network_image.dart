import 'package:flutter/material.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/context_extensions.dart';

class BookNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? iconSize;

  const BookNetworkImage({
    super.key,
    required this.imageUrl,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final double defaultIconSize = iconSize ?? 44;
    final String resolvedUrl = ApiEndpoints.resolveMediaUrl(imageUrl);

    if (resolvedUrl.isEmpty) {
      return ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.menu_book_rounded,
            color: colors.primary,
            size: defaultIconSize,
          ),
        ),
      );
    }

    return Image.network(
      resolvedUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return ColoredBox(
          color: colors.surfaceContainerHighest,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colors.primary,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return ColoredBox(
          color: colors.surfaceContainerHighest,
          child: Center(
            child: Icon(
              Icons.menu_book_rounded,
              color: colors.primary,
              size: defaultIconSize,
            ),
          ),
        );
      },
    );
  }
}
