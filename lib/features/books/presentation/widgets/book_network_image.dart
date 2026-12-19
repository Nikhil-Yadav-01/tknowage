import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';

class BookNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? iconSize;
  final BoxFit fit;
  final Color? placeholderColor;

  const BookNetworkImage({
    super.key,
    required this.imageUrl,
    this.iconSize,
    this.fit = BoxFit.cover,
    this.placeholderColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      fallbackIconSize: iconSize ?? 44,
      placeholderColor: placeholderColor ?? colors.surfaceContainerHighest,
      indicatorColor: colors.primary,
      fallbackIconColor: colors.primary,
    );
  }
}
