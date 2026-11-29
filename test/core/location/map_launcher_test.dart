import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/location/map_launcher.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  group('UrlLauncherMapLauncher Tests', () {
    test('returns invalidCoordinates when latitude or longitude is null or out of range',
        () async {
      const launcher = UrlLauncherMapLauncher();

      expect(
        await launcher.openDirections(latitude: null, longitude: 77.6),
        MapLaunchStatus.invalidCoordinates,
      );
      expect(
        await launcher.openDirections(latitude: 12.9, longitude: null),
        MapLaunchStatus.invalidCoordinates,
      );
      expect(
        await launcher.openDirections(latitude: 95.0, longitude: 77.6),
        MapLaunchStatus.invalidCoordinates,
      );
      expect(
        await launcher.openDirections(latitude: 12.9, longitude: -181.0),
        MapLaunchStatus.invalidCoordinates,
      );
    });

    test('builds platform-appropriate URIs for Android, iOS, macOS, Windows, and Web',
        () {
      final androidUris = UrlLauncherMapLauncher.buildNavigationUris(
        latitude: 12.9784,
        longitude: 77.6408,
        label: 'Blue Tokai',
        platformOverride: TargetPlatform.android,
        isWebOverride: false,
      );
      expect(androidUris.first.scheme, 'geo');
      expect(androidUris.first.toString(), contains('12.978400,77.640800'));
      expect(androidUris.last.toString(), contains('google.com/maps/dir'));

      final iosUris = UrlLauncherMapLauncher.buildNavigationUris(
        latitude: 12.9784,
        longitude: 77.6408,
        platformOverride: TargetPlatform.iOS,
        isWebOverride: false,
      );
      expect(iosUris.first.host, 'maps.apple.com');
      expect(iosUris.last.toString(), contains('google.com/maps/dir'));

      final windowsUris = UrlLauncherMapLauncher.buildNavigationUris(
        latitude: 12.9784,
        longitude: 77.6408,
        platformOverride: TargetPlatform.windows,
        isWebOverride: false,
      );
      expect(windowsUris.length, 1);
      expect(
        windowsUris.single.toString(),
        'https://www.google.com/maps/dir/?api=1&destination=12.978400%2C77.640800',
      );

      final webUris = UrlLauncherMapLauncher.buildNavigationUris(
        latitude: 12.9784,
        longitude: 77.6408,
        isWebOverride: true,
      );
      expect(webUris.length, 1);
      expect(webUris.single.toString(), contains('google.com/maps/dir'));
    });

    test('falls back to secondary URI when primary URI cannot launch and reports unsupportedDevice if all fail',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        final attempted = <Uri>[];
        final fallbackSuccess = UrlLauncherMapLauncher(
          launchOverride: (uri, mode) async {
            attempted.add(uri);
            expect(mode, LaunchMode.externalApplication);
            return attempted.length == 2;
          },
        );

        final status = await fallbackSuccess.openDirections(
          latitude: 12.9784,
          longitude: 77.6408,
          label: 'Blue Tokai',
        );
        expect(status, MapLaunchStatus.launched);
        expect(attempted.length, 2);
        expect(attempted.first.scheme, 'geo');
        expect(attempted.last.host, 'www.google.com');

        final alwaysFail = UrlLauncherMapLauncher(
          launchOverride: (_, _) async => false,
        );
        expect(
          await alwaysFail.openDirections(
            latitude: 12.9784,
            longitude: 77.6408,
          ),
          MapLaunchStatus.unsupportedDevice,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
