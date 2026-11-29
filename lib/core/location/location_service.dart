import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Status codes returned when requesting real device GPS & address details.
enum LocationFetchStatus {
  success,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  coordinatesUnavailable,
}

/// Result returned by [LocationService.fetchCurrentLocation].
/// Never contains fabricated or fallback coordinates.
class LocationFetchResult {
  final LocationFetchStatus status;
  final double? latitude;
  final double? longitude;
  final String? city;
  final String? stateName;
  final String? pincode;
  final String? addressLine;
  final List<String> missingFields;
  final String? message;

  const LocationFetchResult({
    required this.status,
    this.latitude,
    this.longitude,
    this.city,
    this.stateName,
    this.pincode,
    this.addressLine,
    this.missingFields = const [],
    this.message,
  });

  bool get isSuccess => status == LocationFetchStatus.success;
  bool get hasCoordinates => latitude != null && longitude != null;
}

/// Abstract GPS + reverse-geocoding contract for testability.
abstract class LocationService {
  Future<LocationFetchResult> fetchCurrentLocation();
  Future<LocationFetchResult> reverseGeocode(double latitude, double longitude);
  Future<LocationFetchResult?> searchAddress(String query);
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
}

/// Production implementation backed by [Geolocator] and [geocoding].
class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationFetchResult> fetchCurrentLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationFetchResult(
        status: LocationFetchStatus.serviceDisabled,
        message:
            'Device location is turned off. Please enable location services so we can access your real coordinates.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const LocationFetchResult(
          status: LocationFetchStatus.permissionDenied,
          message:
              'Location permission was denied. Please allow location access to detect your address and coordinates.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return const LocationFetchResult(
        status: LocationFetchStatus.permissionDeniedForever,
        message:
            'Location permission is permanently denied. Please enable it in app settings.',
      );
    }

    late final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      return const LocationFetchResult(
        status: LocationFetchStatus.coordinatesUnavailable,
        message:
            'Unable to obtain your live GPS coordinates right now. Ensure GPS signal is clear and try again.',
      );
    }

    return _buildResultFromCoordinates(position.latitude, position.longitude);
  }

  @override
  Future<LocationFetchResult> reverseGeocode(
    double latitude,
    double longitude,
  ) =>
      _buildResultFromCoordinates(latitude, longitude);

  @override
  Future<LocationFetchResult?> searchAddress(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;
    try {
      final matches = await locationFromAddress(trimmed);
      if (matches.isEmpty) {
        return LocationFetchResult(
          status: LocationFetchStatus.coordinatesUnavailable,
          message:
              'No location found for "$trimmed". Try adding city or pincode.',
        );
      }
      final first = matches.first;
      return _buildResultFromCoordinates(first.latitude, first.longitude);
    } catch (_) {
      return const LocationFetchResult(
        status: LocationFetchStatus.coordinatesUnavailable,
        message:
            'Address search is unavailable on this device right now. Tap the map or use GPS instead.',
      );
    }
  }

  Future<LocationFetchResult> _buildResultFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    String? city;
    String? stateName;
    String? pincode;
    String? addressLine;
    final List<String> missingFields = [];

    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        city = _firstNonEmpty([
          place.locality,
          place.subAdministrativeArea,
        ]);
        stateName = _firstNonEmpty([place.administrativeArea]);
        pincode = _cleanPincode(place.postalCode);
        final parts = <String?>[
          place.street,
          place.subLocality,
          city,
          stateName,
          pincode,
        ].whereType<String>().where((s) => s.trim().isNotEmpty).toSet().toList();
        if (parts.isNotEmpty) {
          addressLine = parts.join(', ');
        }
      }
    } catch (_) {
      // Coordinates succeeded, but address lookup failed. Report all address pieces as missing cleanly.
    }

    if (city == null || city.isEmpty) missingFields.add('City');
    if (stateName == null || stateName.isEmpty) missingFields.add('State');
    if (pincode == null || pincode.isEmpty) missingFields.add('Pincode');

    return LocationFetchResult(
      status: LocationFetchStatus.success,
      latitude: latitude,
      longitude: longitude,
      city: city,
      stateName: stateName,
      pincode: pincode,
      addressLine: addressLine,
      missingFields: missingFields,
      message: missingFields.isEmpty
          ? null
          : 'GPS coordinates captured, but ${missingFields.join(', ')} could not be resolved automatically. Please fill them in.',
    );
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty) return c.trim();
    }
    return null;
  }

  String? _cleanPincode(String? raw) {
    if (raw == null) return null;
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 6) return digits;
    return null;
  }

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}

/// Global Riverpod provider exposing [LocationService].
final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});
