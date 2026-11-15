import 'package:flutter/material.dart';

import '../../../../core/constants/app_assets.dart';

class FloatingBook extends StatelessWidget {
  final Animation<double> fadeAnimation;
  final Animation<double> floatAnimation;

  const FloatingBook({
    super.key,
    required this.fadeAnimation,
    required this.floatAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnimation,
      child: AnimatedBuilder(
        animation: floatAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, floatAnimation.value),
            child: child,
          );
        },
        child: SizedBox(
          height: 220,
          width: 220,
          child: Image.asset(
            AppAssets.bookImage,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.auto_stories_rounded,
                color: Colors.white,
                size: 150,
              );
            },
          ),
        ),
      ),
    );
  }
}
