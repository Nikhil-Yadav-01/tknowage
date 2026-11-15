import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ConfirmLocationMap extends StatelessWidget {
  final String mapImage;

  const ConfirmLocationMap({super.key, required this.mapImage});

  @override
  Widget build(BuildContext context) {
    const Color primary = AppColors.primary;

    return Stack(
      children: [
        // MAP BACKGROUND
        Positioned.fill(
          child: Image.network(
            mapImage,
            fit: BoxFit.cover,
            color: Colors.white.withAlpha(35),
            colorBlendMode: BlendMode.lighten,
            errorBuilder: (_, _, _) {
              return const ColoredBox(
                color: Color(0xFFE4E9EE),
                child: Center(
                  child: Icon(Icons.map_outlined, color: primary, size: 80),
                ),
              );
            },
          ),
        ),

        // CENTER LOCATION PIN
        Center(
          child: Transform.translate(
            offset: const Offset(0, -90),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x4400658E),
                        blurRadius: 16,
                        offset: Offset(0, 7),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 9,
                  height: 5,
                  decoration: BoxDecoration(
                    color: primary.withAlpha(90),
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
