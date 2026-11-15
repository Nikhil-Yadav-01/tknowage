import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class BookNetworkImage extends StatelessWidget {
  final String imageUrl;

  const BookNetworkImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Image.network(
      imageUrl,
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
              size: 44,
            ),
          ),
        );
      },
    );
  }
}
