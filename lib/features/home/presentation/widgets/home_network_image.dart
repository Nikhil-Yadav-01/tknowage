import 'package:flutter/material.dart';
import '../../../../shared/presentation/components/app_cached_network_image.dart';

class HomeNetworkImage extends StatelessWidget {
  final String imageUrl;

  const HomeNetworkImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return AppCachedNetworkImage(
      imageUrl: imageUrl,
      placeholderColor: const Color(0xFFEAEFF4),
      indicatorColor: const Color(0xFF00658E),
      fallbackIconColor: const Color(0xFF00658E),
    );
  }
}
