import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ConfirmLocationMap extends StatelessWidget {
  final String mapImage;
  final bool isSatellite;

  const ConfirmLocationMap({
    super.key,
    required this.mapImage,
    this.isSatellite = false,
  });

  @override
  Widget build(BuildContext context) {
    const Color primary = AppColors.primary;

    return Stack(
      children: [
        // MAP BACKGROUND
        Positioned.fill(
          child: mapImage.isNotEmpty
              ? Image.network(
                  mapImage,
                  fit: BoxFit.cover,
                  color: isSatellite
                      ? Colors.black.withAlpha(70)
                      : Colors.white.withAlpha(35),
                  colorBlendMode:
                      isSatellite ? BlendMode.darken : BlendMode.lighten,
                  errorBuilder: (_, _, _) {
                    return ColoredBox(
                      color: isSatellite
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFE4E9EE),
                      child: const Center(
                        child:
                            Icon(Icons.map_outlined, color: primary, size: 80),
                      ),
                    );
                  },
                )
              : ColoredBox(
                  color: isSatellite
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFE4E9EE),
                  child: const Center(
                    child: Icon(Icons.map_outlined, color: primary, size: 80),
                  ),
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
