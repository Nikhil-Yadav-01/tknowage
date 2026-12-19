import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';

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
        child: AppCachedNetworkImage(
          imageUrl: imageUrl,
          placeholderColor: colors.surfaceContainer,
          indicatorColor: colors.primary,
          fallbackIconColor: colors.primary,
          fallbackIconSize: 38,
        ),
      ),
    );
  }
}
