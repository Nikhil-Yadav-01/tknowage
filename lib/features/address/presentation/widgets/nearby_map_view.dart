import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class NearbyMapView extends StatelessWidget {
  final String mapImage;
  final VoidCallback onTap;

  const NearbyMapView({super.key, required this.mapImage, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = colors.primary;
    final textColor = colors.onSurface;

    return Container(
      height: 192,
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant.withAlpha(80)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (mapImage.isNotEmpty)
              Image.network(
                mapImage,
                fit: BoxFit.cover,
                color: colors.surface.withAlpha(115),
                colorBlendMode: BlendMode.lighten,
                errorBuilder: (_, _, _) {
                  return ColoredBox(
                    color: colors.surfaceContainer,
                    child: Center(
                      child: Icon(Icons.map_outlined, color: primary, size: 52),
                    ),
                  );
                },
              )
            else
              ColoredBox(
                color: colors.surfaceContainer,
                child: Center(
                  child: Icon(Icons.map_outlined, color: primary, size: 52),
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [colors.surface.withAlpha(220), Colors.transparent],
                ),
              ),
            ),
            Center(
              child: Material(
                color: colors.surface.withAlpha(235),
                borderRadius: BorderRadius.circular(40),
                elevation: 4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.map_outlined, color: primary),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Open Interactive Map',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
