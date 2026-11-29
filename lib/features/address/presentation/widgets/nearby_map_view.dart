import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/t9a_map_view.dart';

/// Compact live map preview card on Saved Addresses opening [ConfirmLocationScreen].
class NearbyMapView extends StatelessWidget {
  final double latitude;
  final double longitude;
  final VoidCallback onTap;

  const NearbyMapView({
    super.key,
    this.latitude = 12.9352,
    this.longitude = 77.6245,
    required this.onTap,
  });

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
            IgnorePointer(
              child: T9AMapView(
                latitude: latitude,
                longitude: longitude,
                zoom: 13.5,
                interactive: false,
                markers: [
                  T9AMapMarker(latitude: latitude, longitude: longitude),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [colors.surface.withAlpha(190), Colors.transparent],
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
