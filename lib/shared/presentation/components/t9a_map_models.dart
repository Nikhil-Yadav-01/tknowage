import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// Optional global test hook to override tile HTTP fetching during widget tests.
class T9AMapConfig {
  T9AMapConfig._();

  static TileProvider? tileProviderOverride;

  /// Installs a zero-network 1x1 transparent PNG tile provider for tests.
  static void enableOfflineTestTiles() {
    tileProviderOverride = _MemoryTileProvider();
  }

  /// Restores default live network tiles.
  static void reset() {
    tileProviderOverride = null;
  }
}

class _MemoryTileProvider extends TileProvider {
  static final Uint8List _transparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_transparentPng);
  }
}

/// Marker definition rendered by [T9AMapView].
class T9AMapMarker {
  final double latitude;
  final double longitude;
  final String? label;
  final IconData icon;
  final Color? color;

  const T9AMapMarker({
    required this.latitude,
    required this.longitude,
    this.label,
    this.icon = Icons.location_on_rounded,
    this.color,
  });
}
