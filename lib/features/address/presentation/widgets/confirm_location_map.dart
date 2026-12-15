import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/presentation/components/t9a_map_view.dart';

/// Interactive real map viewport with a centered pin aligned 1:1 with camera center.
class ConfirmLocationMap extends StatelessWidget {
  final double latitude;
  final double longitude;
  final double zoom;
  final bool isSatellite;
  final MapController? mapController;
  final void Function(double latitude, double longitude)? onCenterChanged;
  final ValueChanged<double>? onZoomChanged;
  final void Function(double latitude, double longitude)? onTap;

  const ConfirmLocationMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.zoom = 15.5,
    this.isSatellite = false,
    this.mapController,
    this.onCenterChanged,
    this.onZoomChanged,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const Color primary = AppColors.primary;

    return Stack(
      children: [
        Positioned.fill(
          child: T9AMapView(
            latitude: latitude,
            longitude: longitude,
            zoom: zoom,
            isSatellite: isSatellite,
            mapController: mapController,
            onCenterChanged: onCenterChanged,
            onZoomChanged: onZoomChanged,
            onTap: onTap,
          ),
        ),
        IgnorePointer(
          child: Center(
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
