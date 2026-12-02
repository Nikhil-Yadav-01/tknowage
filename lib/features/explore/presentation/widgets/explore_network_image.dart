import 'package:flutter/material.dart';

import '../../../../core/network/api_endpoints.dart';

class ExploreNetworkImage extends StatelessWidget {
  final String imageUrl;

  const ExploreNetworkImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final String resolvedUrl = ApiEndpoints.resolveMediaUrl(imageUrl);
    if (resolvedUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFEAEFF4),
        child: Center(
          child: Icon(
            Icons.menu_book_rounded,
            color: Color(0xFF00658E),
            size: 42,
          ),
        ),
      );
    }

    return Image.network(
      resolvedUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return const ColoredBox(
          color: Color(0xFFEAEFF4),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF00658E),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return const ColoredBox(
          color: Color(0xFFEAEFF4),
          child: Center(
            child: Icon(
              Icons.menu_book_rounded,
              color: Color(0xFF00658E),
              size: 42,
            ),
          ),
        );
      },
    );
  }
}
