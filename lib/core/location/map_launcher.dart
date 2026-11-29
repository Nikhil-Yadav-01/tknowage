import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Outcome of attempting to hand off route directions to the OS maps app/browser.
enum MapLaunchStatus {
  launched,
  invalidCoordinates,
  unsupportedDevice,
}

/// Abstract cross-platform maps directions launcher for testability.
abstract class MapLauncher {
  Future<MapLaunchStatus> openDirections({
    required double? latitude,
    required double? longitude,
    String? label,
  });
}

typedef UrlLaunchHandler = Future<bool> Function(Uri uri, LaunchMode mode);

/// Production [MapLauncher] backed by [url_launcher].
///
/// Opens the native maps app on Android (`geo:`), Apple Maps on iOS/macOS,
/// and Google Maps Directions in the browser on Web/Windows/Linux, with
/// automatic HTTPS fallback on mobile.
class UrlLauncherMapLauncher implements MapLauncher {
  final UrlLaunchHandler? launchOverride;

  const UrlLauncherMapLauncher({this.launchOverride});

  /// Validates finite coordinates strictly within Earth lat/lng bounds.
  static bool hasValidCoordinates(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return false;
    if (!latitude.isFinite || !longitude.isFinite) return false;
    return latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180;
  }

  /// Builds ordered primary + fallback direction URIs for the target platform.
  static List<Uri> buildNavigationUris({
    required double latitude,
    required double longitude,
    String? label,
    TargetPlatform? platformOverride,
    bool isWebOverride = kIsWeb,
  }) {
    final lat = latitude.toStringAsFixed(6);
    final lng = longitude.toStringAsFixed(6);
    final googleDirections = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$lat,$lng',
    });

    if (isWebOverride) {
      return [googleDirections];
    }

    final platform = platformOverride ?? defaultTargetPlatform;
    final cleanLabel = label?.trim() ?? '';

    switch (platform) {
      case TargetPlatform.android:
        final geoQuery = cleanLabel.isNotEmpty
            ? '$lat,$lng(${Uri.encodeComponent(cleanLabel)})'
            : '$lat,$lng';
        return [
          Uri.parse('geo:$lat,$lng?q=$geoQuery'),
          googleDirections,
        ];
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return [
          Uri.https('maps.apple.com', '/', {'daddr': '$lat,$lng'}),
          googleDirections,
        ];
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return [googleDirections];
    }
  }

  @override
  Future<MapLaunchStatus> openDirections({
    required double? latitude,
    required double? longitude,
    String? label,
  }) async {
    if (!hasValidCoordinates(latitude, longitude)) {
      return MapLaunchStatus.invalidCoordinates;
    }

    final uris = buildNavigationUris(
      latitude: latitude!,
      longitude: longitude!,
      label: label,
    );
    final mode =
        kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication;

    for (final uri in uris) {
      try {
        final launched = launchOverride != null
            ? await launchOverride!(uri, mode)
            : await launchUrl(uri, mode: mode);
        if (launched) {
          return MapLaunchStatus.launched;
        }
      } catch (_) {
        // Try next fallback URI cleanly.
      }
    }

    return MapLaunchStatus.unsupportedDevice;
  }
}

/// Global Riverpod provider exposing [MapLauncher].
final mapLauncherProvider = Provider<MapLauncher>((ref) {
  return const UrlLauncherMapLauncher();
});
