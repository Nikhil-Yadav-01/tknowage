import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/utils/context_extensions.dart';
import 't9a_map_models.dart';

export 't9a_map_models.dart';

/// Centralized reusable OpenStreetMap / Esri real map widget for T9A.
class T9AMapView extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double zoom;
  final bool isSatellite;
  final bool interactive;
  final MapController? mapController;
  final List<T9AMapMarker> markers;
  final void Function(double latitude, double longitude)? onCenterChanged;
  final ValueChanged<double>? onZoomChanged;
  final void Function(double latitude, double longitude)? onTap;

  const T9AMapView({
    super.key,
    required this.latitude,
    required this.longitude,
    this.zoom = 14.5,
    this.isSatellite = false,
    this.interactive = true,
    this.mapController,
    this.markers = const [],
    this.onCenterChanged,
    this.onZoomChanged,
    this.onTap,
  });

  @override
  State<T9AMapView> createState() => _T9AMapViewState();
}

class _T9AMapViewState extends State<T9AMapView> {
  static const _osmUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const _satelliteUrl =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  late final MapController _controller;
  late final bool _ownsController;
  final TileProvider _networkTileProvider = CancellableNetworkTileProvider();
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.mapController == null;
    _controller = widget.mapController ?? MapController();
  }

  @override
  void didUpdateWidget(covariant T9AMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_mapReady) return;

    final parentCoordsChanged =
        (oldWidget.latitude - widget.latitude).abs() > 0.0001 ||
            (oldWidget.longitude - widget.longitude).abs() > 0.0001;
    final parentZoomChanged = (oldWidget.zoom - widget.zoom).abs() > 0.05;
    if (!parentCoordsChanged && !parentZoomChanged) return;

    final currentCenter = _controller.camera.center;
    final currentZoom = _controller.camera.zoom;
    final shouldMoveCoords = parentCoordsChanged &&
        ((currentCenter.latitude - widget.latitude).abs() > 0.0001 ||
            (currentCenter.longitude - widget.longitude).abs() > 0.0001);
    final shouldMoveZoom =
        parentZoomChanged && (currentZoom - widget.zoom).abs() > 0.05;

    if (shouldMoveCoords || shouldMoveZoom) {
      _controller.move(
        shouldMoveCoords
            ? LatLng(widget.latitude, widget.longitude)
            : currentCenter,
        shouldMoveZoom ? widget.zoom : currentZoom,
      );
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ColoredBox(
      color: widget.isSatellite
          ? const Color(0xFF1E293B)
          : colors.surfaceContainerLow,
      child: FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: LatLng(widget.latitude, widget.longitude),
          initialZoom: widget.zoom,
          minZoom: 3,
          maxZoom: 18,
          interactionOptions: InteractionOptions(
            flags: widget.interactive
                ? InteractiveFlag.all
                : InteractiveFlag.none,
          ),
          onMapReady: () {
            _mapReady = true;
          },
          onTap: widget.onTap != null
              ? (_, point) => widget.onTap!(point.latitude, point.longitude)
              : null,
          onMapEvent: (event) {
            if (event.source == MapEventSource.mapController) return;
            if (widget.onCenterChanged != null &&
                (event is MapEventMoveEnd ||
                    event is MapEventFlingAnimationEnd ||
                    event is MapEventDoubleTapZoomEnd ||
                    event is MapEventScrollWheelZoom)) {
              widget.onCenterChanged!(
                event.camera.center.latitude,
                event.camera.center.longitude,
              );
            }
            if (widget.onZoomChanged != null &&
                (event is MapEventMoveEnd ||
                    event is MapEventDoubleTapZoomEnd ||
                    event is MapEventScrollWheelZoom ||
                    event is MapEventFlingAnimationEnd)) {
              widget.onZoomChanged!(event.camera.zoom);
            }
          },
        ),
        children: [
          TileLayer(
            urlTemplate: widget.isSatellite ? _satelliteUrl : _osmUrl,
            userAgentPackageName: 'com.tknowage.app',
            tileProvider:
                T9AMapConfig.tileProviderOverride ?? _networkTileProvider,
          ),
          if (widget.markers.isNotEmpty)
            MarkerLayer(
              markers: widget.markers.map((marker) {
                final pinColor = marker.color ?? colors.primary;
                return Marker(
                  point: LatLng(marker.latitude, marker.longitude),
                  width: marker.label != null ? 140 : 44,
                  height: marker.label != null ? 64 : 44,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (marker.label != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22000000),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            marker.label!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: pinColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(marker.icon, color: Colors.white, size: 16),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
