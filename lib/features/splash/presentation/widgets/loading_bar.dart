import 'package:flutter/material.dart';

class LoadingBar extends StatelessWidget {
  final Animation<double> loadingAnimation;

  const LoadingBar({super.key, required this.loadingAnimation});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 90),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double indicatorWidth = 90;
          final double travelDistance = constraints.maxWidth + indicatorWidth;

          return ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: Container(
              height: 3,
              color: Colors.white24,
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: loadingAnimation,
                    builder: (context, child) {
                      return Positioned(
                        left:
                            (loadingAnimation.value * travelDistance) -
                            indicatorWidth,
                        child: child!,
                      );
                    },
                    child: Container(
                      width: indicatorWidth,
                      height: 3,
                      decoration: BoxDecoration(
                        color: const Color(0xFF35B6F6),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
