import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_service.dart';
import '../../data/repositories/address_repository_provider.dart';
import '../../data/repositories/http_address_repository.dart';
import '../../domain/models/confirm_location_state.dart';

/// Riverpod family AsyncNotifier controlling the confirm location flow.
class ConfirmLocationController
    extends AutoDisposeFamilyAsyncNotifier<ConfirmLocationState, String?> {
  int _geocodeRequestId = 0;
  Future<void>? _pendingGeocodeFuture;

  @override
  FutureOr<ConfirmLocationState> build(String? arg) async {
    final repo = ref.watch(addressRepositoryProvider);

    if (arg != null && arg.trim().isNotEmpty) {
      return ConfirmLocationState(selectedAddress: arg.trim());
    }

    if (repo is HttpAddressRepository) {
      final initial = await repo.resolveInitialLocation();
      if (initial != null && initial.hasCoordinates) {
        final addr = (initial.addressLine?.trim().isNotEmpty ?? false)
            ? initial.addressLine!.trim()
            : 'Lat: ${initial.latitude!.toStringAsFixed(4)}, Lng: ${initial.longitude!.toStringAsFixed(4)}';
        return ConfirmLocationState(
          selectedAddress: addr,
          latitude: initial.latitude!,
          longitude: initial.longitude!,
          city: initial.city ?? '',
          stateName: initial.stateName ?? '',
          postalCode: initial.pincode ?? '',
        );
      }
    }

    final detected = await repo.reverseGeocodeLocation();
    if (detected.trim().isNotEmpty) {
      return ConfirmLocationState(selectedAddress: detected.trim());
    }

    return const ConfirmLocationState();
  }

  /// Seeds exact coordinates when reopening an already-selected location.
  void seedInitialLocation({
    required double latitude,
    required double longitude,
    String? address,
  }) {
    final current = state.valueOrNull;
    if (current == null) return;
    final cleanAddress = address?.trim() ?? '';
    state = AsyncData(
      current.copyWith(
        latitude: latitude,
        longitude: longitude,
        selectedAddress: cleanAddress.isNotEmpty
            ? cleanAddress
            : current.selectedAddress,
      ),
    );
  }

  /// Updates the currently selected address text (e.g. from search bar).
  void updateAddress(String address) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedAddress: address));
  }

  /// Updates the chosen address category label (Home, Work, Other).
  void updateLabel(String label) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedLabel: label));
  }

  /// Updates the flat or building number field.
  void updateFlat(String flat) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(flat: flat));
  }

  /// Updates the optional floor number field.
  void updateFloor(String floor) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(floor: floor));
  }

  /// Updates the optional landmark field.
  void updateLandmark(String landmark) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(landmark: landmark));
  }

  /// Updates the city field.
  void updateCity(String city) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(city: city));
  }

  /// Updates the postal code / pincode field.
  void updatePostalCode(String postalCode) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(postalCode: postalCode));
  }

  /// Toggles whether this location should be saved as the default address.
  void updateIsDefault(bool isDefault) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(isDefault: isDefault));
  }

  /// Toggles satellite preview mode on the interactive map.
  void toggleSatelliteView() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(isSatelliteView: !current.isSatelliteView),
    );
  }

  /// Triggers a real GPS fetch + reverse geocoding, moving map coordinates.
  Future<String> fetchLiveLocation() async {
    final current = state.valueOrNull;
    if (current == null) return '';

    state = AsyncData(current.copyWith(isLocating: true));
    try {
      final locationService = ref.read(locationServiceProvider);
      final gpsResult = await locationService.fetchCurrentLocation();
      final latest = state.valueOrNull ?? current;
      if (gpsResult.isSuccess && gpsResult.hasCoordinates) {
        final resolvedAddress = (gpsResult.addressLine?.isNotEmpty ?? false)
            ? gpsResult.addressLine!
            : 'Lat: ${gpsResult.latitude!.toStringAsFixed(4)}, Lng: ${gpsResult.longitude!.toStringAsFixed(4)}';
        state = AsyncData(
          latest.copyWith(
            latitude: gpsResult.latitude,
            longitude: gpsResult.longitude,
            selectedAddress: resolvedAddress,
            city: gpsResult.city ?? latest.city,
            stateName: gpsResult.stateName ?? latest.stateName,
            postalCode: gpsResult.pincode ?? latest.postalCode,
            isLocating: false,
          ),
        );
        return resolvedAddress;
      }

      // Fallback to repository reverse geocoding using current map center
      final repo = ref.read(addressRepositoryProvider);
      final liveAddress = await repo.reverseGeocodeLocation(
        latitude: latest.latitude,
        longitude: latest.longitude,
      );
      final finalAddress =
          liveAddress.isNotEmpty ? liveAddress : latest.selectedAddress;
      state = AsyncData(
        latest.copyWith(
          selectedAddress: finalAddress,
          isLocating: false,
        ),
      );
      return finalAddress;
    } catch (_) {
      final latest = state.valueOrNull ?? current;
      state = AsyncData(latest.copyWith(isLocating: false));
      rethrow;
    }
  }

  /// Updates map pin coordinates after user pan/tap and reverse-geocodes address.
  Future<void> updateCoordinates(double latitude, double longitude) {
    final current = state.valueOrNull;
    if (current == null) return Future<void>.value();

    final requestId = ++_geocodeRequestId;
    final coordFallback =
        'Selected location (${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)})';

    state = AsyncData(
      current.copyWith(
        latitude: latitude,
        longitude: longitude,
        selectedAddress: coordFallback,
        city: '',
        stateName: '',
        postalCode: '',
      ),
    );

    final future = _resolveCoordinates(requestId, latitude, longitude);
    _pendingGeocodeFuture = future;
    return future;
  }

  Future<void> _resolveCoordinates(
    int requestId,
    double latitude,
    double longitude,
  ) async {
    try {
      final geocoded = await ref
          .read(locationServiceProvider)
          .reverseGeocode(latitude, longitude);
      if (requestId != _geocodeRequestId) return;
      final latest = state.valueOrNull;
      if (latest == null) return;
      if ((geocoded.addressLine?.isNotEmpty ?? false) ||
          (geocoded.city?.isNotEmpty ?? false) ||
          (geocoded.stateName?.isNotEmpty ?? false) ||
          (geocoded.pincode?.isNotEmpty ?? false)) {
        state = AsyncData(
          latest.copyWith(
            selectedAddress: (geocoded.addressLine?.isNotEmpty ?? false)
                ? geocoded.addressLine
                : latest.selectedAddress,
            city: geocoded.city ?? latest.city,
            stateName: geocoded.stateName ?? latest.stateName,
            postalCode: geocoded.pincode ?? latest.postalCode,
          ),
        );
      }
    } catch (_) {
      // Keep coordinates & coordinate fallback label updated even offline.
    }
  }

  /// Searches an address query, moving coordinates when geocoder resolves a match.
  Future<void> searchAddress(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final current = state.valueOrNull;
    if (current == null) return;
    final requestId = ++_geocodeRequestId;
    state = AsyncData(
      current.copyWith(
        selectedAddress: trimmed,
        city: '',
        stateName: '',
        postalCode: '',
      ),
    );

    try {
      final match =
          await ref.read(locationServiceProvider).searchAddress(trimmed);
      if (requestId != _geocodeRequestId) return;
      final latest = state.valueOrNull;
      if (latest != null && match != null && match.hasCoordinates) {
        state = AsyncData(
          latest.copyWith(
            latitude: match.latitude,
            longitude: match.longitude,
            selectedAddress: (match.addressLine?.isNotEmpty ?? false)
                ? match.addressLine
                : trimmed,
            city: match.city ?? latest.city,
            stateName: match.stateName ?? latest.stateName,
            postalCode: match.pincode ?? latest.postalCode,
          ),
        );
      }
    } catch (_) {
      // Text address remains updated cleanly even offline
    }
  }

  /// Validates and prepares the structured address payload for saving.
  Future<Map<String, String>?> submitAddress() async {
    final pending = _pendingGeocodeFuture;
    if (pending != null) {
      try {
        await pending.timeout(const Duration(seconds: 2));
      } catch (_) {}
    }

    final current = state.valueOrNull;
    if (current == null) return null;

    final payload = current.toAddressPayload();
    state = AsyncData(current.copyWith(isSubmitting: true));

    try {
      final repo = ref.read(addressRepositoryProvider);
      await repo.validateAddressPayload(payload);
      state = AsyncData(current.copyWith(isSubmitting: false));
      return payload;
    } catch (e) {
      state = AsyncData(current.copyWith(isSubmitting: false));
      rethrow;
    }
  }

  /// Refreshes the confirm location state.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

/// Provider for [ConfirmLocationController] scoped to an optional initial address query.
final confirmLocationControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ConfirmLocationController, ConfirmLocationState, String?>(
  ConfirmLocationController.new,
);
