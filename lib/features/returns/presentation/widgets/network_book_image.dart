import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class NetworkBookImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const NetworkBookImage({
    required this.imageUrl,
    required this.width,
    required this.height,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;

            return ColoredBox(
              color: colors.surfaceContainer,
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
              color: colors.surfaceContainer,
              child: Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  color: colors.primary,
                  size: 38,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
