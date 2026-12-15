import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/location/map_launcher.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import 't9a_map_view.dart';

/// Opens a reusable modal bottom sheet displaying an interactive [T9AMapView]
/// with zoom controls and markers (used by Book Details availability map).
Future<void> showT9AInteractiveMapSheet(
  BuildContext context, {
  required String title,
  required double latitude,
  required double longitude,
  List<T9AMapMarker> markers = const [],
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _T9AInteractiveMapSheet(
        title: title,
        latitude: latitude,
        longitude: longitude,
        markers: markers,
      );
    },
  );
}

class _T9AInteractiveMapSheet extends StatefulWidget {
  final String title;
  final double latitude;
  final double longitude;
  final List<T9AMapMarker> markers;

  const _T9AInteractiveMapSheet({
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.markers,
  });

  @override
  State<_T9AInteractiveMapSheet> createState() =>
      _T9AInteractiveMapSheetState();
}

class _T9AInteractiveMapSheetState extends State<_T9AInteractiveMapSheet> {
  final MapController _mapController = MapController();
  bool _isSatellite = false;
  double _zoom = 14.5;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _changeZoom(double delta) {
    LatLng center;
    double currentZoom;
    try {
      center = _mapController.camera.center;
      currentZoom = _mapController.camera.zoom;
    } catch (_) {
      center = LatLng(widget.latitude, widget.longitude);
      currentZoom = _zoom;
    }
    final nextZoom = (currentZoom + delta).clamp(3.0, 18.0);
    setState(() => _zoom = nextZoom);
    _mapController.move(center, nextZoom);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.72,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              children: [
                Icon(Icons.map_rounded, color: colors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _isSatellite ? 'Street view' : 'Satellite view',
                  onPressed: () => setState(() => _isSatellite = !_isSatellite),
                  icon: Icon(
                    _isSatellite
                        ? Icons.map_outlined
                        : Icons.satellite_alt_rounded,
                  ),
                ),
                IconButton(
                  tooltip: 'Close map',
                  onPressed: () => AppNavigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: T9AMapView(
                    latitude: widget.latitude,
                    longitude: widget.longitude,
                    zoom: _zoom,
                    isSatellite: _isSatellite,
                    mapController: _mapController,
                    markers: widget.markers,
                    onZoomChanged: (z) => _zoom = z,
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 24,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'map_modal_zoom_in',
                        onPressed: () => _changeZoom(1),
                        child: const Icon(Icons.add_rounded),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'map_modal_zoom_out',
                        onPressed: () => _changeZoom(-1),
                        child: const Icon(Icons.remove_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Launches external directions via [launcher] and surfaces explicit
/// user feedback when coordinates are missing or maps cannot be opened.
Future<void> openDirectionsWithFeedback(
  BuildContext context,
  MapLauncher launcher, {
  required double? latitude,
  required double? longitude,
  required String placeName,
}) async {
  final status = await launcher.openDirections(
    latitude: latitude,
    longitude: longitude,
    label: placeName,
  );
  if (!context.mounted) return;

  switch (status) {
    case MapLaunchStatus.launched:
      break;
    case MapLaunchStatus.invalidCoordinates:
      context.showWarningSnackBar(
        'Location coordinates are unavailable for $placeName.',
      );
    case MapLaunchStatus.unsupportedDevice:
      context.showErrorSnackBar(
        'Unable to open a maps application on this device.',
      );
  }
}
