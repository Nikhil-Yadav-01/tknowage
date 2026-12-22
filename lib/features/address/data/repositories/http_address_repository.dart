import 'package:geolocator/geolocator.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/models/saved_address.dart';
import '../../domain/repositories/address_repository.dart';
import '../dto/address_dtos.dart';

/// Live HTTP implementation of [AddressRepository] backed by `https://api.tknowage.in`.
///
/// Uses `/api/UserAddress/get`, `/api/UserAddress/add`, and
/// `/api/UserAddress/update/{id}`. Distance is computed dynamically from the
/// device's permitted coordinates when available.
class HttpAddressRepository implements AddressRepository {
  final ApiClient _apiClient;
  final LocationService? locationService;
  final bool Function()? _readIsGuestSession;
  final Future<(double, double)?> Function()? _readCurrentCoordinates;

  const HttpAddressRepository(
    this._apiClient, {
    this.locationService,
    bool Function()? isGuestSession,
    Future<(double, double)?> Function()? currentCoordinatesProvider,
  })  : _readIsGuestSession = isGuestSession,
        _readCurrentCoordinates = currentCoordinatesProvider;

  bool get _hasAuthenticatedUser =>
      !(_readIsGuestSession?.call() ?? false) &&
      (_apiClient.authToken?.trim().isNotEmpty ?? false);

  void _requireAuthenticated() {
    if (!_hasAuthenticatedUser) {
      throw const ServerFailure(
        'Please sign in to manage your saved addresses.',
        401,
      );
    }
  }

  @override
  Future<List<SavedAddress>> getSavedAddresses() async {
    _requireAuthenticated();

    final result = await _apiClient.get<List<AddressDto>>(
      endpoint: ApiEndpoints.addressGet,
      parser: AddressDto.listFromResponse,
    );

    final dtos = result.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) {
        final failure = AppFailure.fromResult(message, ex);
        if (failure is ServerFailure &&
            failure.statusCode == 404 &&
            failure.message.toLowerCase().contains('no address')) {
          return const <AddressDto>[];
        }
        throw failure;
      },
    );

    final userCoords = await _resolveDeviceCoordinatesSafely();
    final mapped = dtos
        .map(
          (dto) => dto.toDomain(
            distance: _formatDistance(userCoords, dto.latitude, dto.longitude),
          ),
        )
        .toList();

    mapped.sort((a, b) {
      if (a.isDefault == b.isDefault) return 0;
      return a.isDefault ? -1 : 1;
    });

    return mapped;
  }

  @override
  Future<SavedAddress> addAddress(SavedAddress address) async {
    _requireAuthenticated();

    final dto = AddressDto.fromDomain(address);
    final result = await _apiClient.post<dynamic>(
      endpoint: ApiEndpoints.addressAdd,
      data: dto.toJson(),
      unwrapData: false,
      parser: (data) => data,
    );

    final raw = result.fold(
      onSuccess: (val) => val,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final parsed = _extractSingleAddress(raw);
    if (parsed != null && parsed.id != null) {
      final userCoords = await _resolveDeviceCoordinatesSafely();
      return parsed.toDomain(
        distance: _formatDistance(userCoords, parsed.latitude, parsed.longitude),
      );
    }

    // Backend /api/UserAddress/add may return `{}` without the generated integer ID;
    // re-fetch saved addresses so subsequent edits have a valid server ID.
    final refreshed = await getSavedAddresses();
    if (refreshed.isNotEmpty) {
      final targetLine1 = (dto.addressLine1 ?? '').trim().toLowerCase();
      for (final item in refreshed.reversed) {
        if (targetLine1.isNotEmpty &&
            (item.addressLine1 ?? item.primaryLine).trim().toLowerCase() ==
                targetLine1) {
          return item;
        }
      }
      return refreshed.last;
    }

    return address;
  }

  @override
  Future<SavedAddress> updateAddress(SavedAddress address) async {
    _requireAuthenticated();

    final parsedId = int.tryParse(address.id.trim());
    if (parsedId == null) {
      throw const ValidationFailure(
        'Cannot update this address because its server ID is missing.',
      );
    }

    final dto = AddressDto.fromDomain(address);
    final result = await _apiClient.put<dynamic>(
      endpoint: ApiEndpoints.addressUpdate(parsedId),
      data: dto.toJson(),
      unwrapData: false,
      parser: (data) => data,
    );

    final raw = result.fold(
      onSuccess: (val) => val,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final parsed = _extractSingleAddress(raw);
    final userCoords = await _resolveDeviceCoordinatesSafely();
    if (parsed != null) {
      final resolved = parsed.id != null
          ? AddressDto(
              id: parsed.id,
              addressUuid: parsed.addressUuid ?? address.addressUuid,
              fullAddress: parsed.fullAddress ?? dto.fullAddress,
              addressLine1: parsed.addressLine1 ?? dto.addressLine1,
              addressLine2: parsed.addressLine2 ?? dto.addressLine2,
              city: parsed.city ?? dto.city,
              state: parsed.state ?? dto.state,
              postalCode: parsed.postalCode ?? dto.postalCode,
              country: parsed.country ?? dto.country,
              latitude: parsed.latitude ?? dto.latitude,
              longitude: parsed.longitude ?? dto.longitude,
              isDefault: parsed.isDefault,
            )
          : AddressDto(
              id: parsedId,
              addressUuid: parsed.addressUuid ?? address.addressUuid,
              fullAddress: parsed.fullAddress ?? dto.fullAddress,
              addressLine1: parsed.addressLine1 ?? dto.addressLine1,
              addressLine2: parsed.addressLine2 ?? dto.addressLine2,
              city: parsed.city ?? dto.city,
              state: parsed.state ?? dto.state,
              postalCode: parsed.postalCode ?? dto.postalCode,
              country: parsed.country ?? dto.country,
              latitude: parsed.latitude ?? dto.latitude,
              longitude: parsed.longitude ?? dto.longitude,
              isDefault: parsed.isDefault,
            );
      return resolved.toDomain(
        distance: _formatDistance(
          userCoords,
          resolved.latitude,
          resolved.longitude,
        ),
      );
    }

    return dto.toDomain(
      distance: _formatDistance(userCoords, dto.latitude, dto.longitude),
    );
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    _requireAuthenticated();
    // Server has no DELETE /api/UserAddress endpoint in Swagger / API spec yet.
    throw const ServerFailure(
      'Deleting addresses is not yet supported by the server.',
      501,
    );
  }

  @override
  Future<String> reverseGeocodeLocation({
    double? latitude,
    double? longitude,
  }) async {
    final service = locationService;
    if (service == null) return '';

    try {
      if (latitude != null && longitude != null) {
        final res = await service.reverseGeocode(latitude, longitude);
        return res.addressLine?.trim() ?? '';
      }

      final coords = await _resolveDeviceCoordinatesSafely();
      if (coords == null) return '';
      final res = await service.reverseGeocode(coords.$1, coords.$2);
      return res.addressLine?.trim() ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Resolves real initial GPS coordinates and reverse-geocoded metadata
  /// together (returns null if location permission/service is unavailable).
  Future<LocationFetchResult?> resolveInitialLocation() async {
    final service = locationService;
    if (service == null) return null;

    try {
      final coords = await _resolveDeviceCoordinatesSafely();
      if (coords == null) return null;
      return await service.reverseGeocode(coords.$1, coords.$2);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> validateAddressPayload(Map<String, String> payload) async {
    final address = payload['address']?.trim() ?? '';
    final flat = (payload['flat'] ?? payload['addressLine1'] ?? '').trim();
    if (address.isEmpty || flat.isEmpty) {
      throw const ValidationFailure(
        'Please fill in all required address fields.',
      );
    }
    return true;
  }

  AddressDto? _extractSingleAddress(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final payload = raw['data'] is Map<String, dynamic>
        ? raw['data'] as Map<String, dynamic>
        : raw;
    if (payload.containsKey('id') ||
        payload.containsKey('addressId') ||
        payload.containsKey('addressLine1')) {
      return AddressDto.fromJson(payload);
    }
    return null;
  }

  Future<(double, double)?> _resolveDeviceCoordinatesSafely() async {
    if (_readCurrentCoordinates != null) {
      try {
        return await _readCurrentCoordinates.call();
      } catch (_) {
        return null;
      }
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return null;
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null &&
          !(lastKnown.latitude == 0 && lastKnown.longitude == 0)) {
        return (lastKnown.latitude, lastKnown.longitude);
      }

      final current = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 3),
        ),
      );
      if (current.latitude == 0 && current.longitude == 0) return null;
      return (current.latitude, current.longitude);
    } catch (_) {
      return null;
    }
  }

  String _formatDistance(
    (double, double)? userCoords,
    double? targetLat,
    double? targetLng,
  ) {
    if (userCoords == null ||
        targetLat == null ||
        targetLng == null ||
        (targetLat == 0 && targetLng == 0)) {
      return 'Distance unavailable';
    }
    final meters = Geolocator.distanceBetween(
      userCoords.$1,
      userCoords.$2,
      targetLat,
      targetLng,
    );
    if (meters < 1000) {
      return '${meters.round()} m away';
    }
    final km = meters / 1000.0;
    return '${km.toStringAsFixed(1)} km away';
  }
}
