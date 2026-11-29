import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/location/location_service.dart';
import '../../data/repositories/address_repository_provider.dart';
import '../../domain/models/confirm_location_state.dart';

/// Riverpod family AsyncNotifier controlling the confirm location flow.
class ConfirmLocationController
    extends AutoDisposeFamilyAsyncNotifier<ConfirmLocationState, String?> {
  @override
  FutureOr<ConfirmLocationState> build(String? arg) async {
    final repo = ref.watch(addressRepositoryProvider);

    if (arg != null && arg.trim().isNotEmpty) {
      return ConfirmLocationState(selectedAddress: arg.trim());
    }

    final detected = await repo.reverseGeocodeLocation();
    if (detected.trim().isNotEmpty) {
      return ConfirmLocationState(selectedAddress: detected.trim());
    }

    return const ConfirmLocationState();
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
      if (gpsResult.isSuccess && gpsResult.hasCoordinates) {
        final resolvedAddress = (gpsResult.addressLine?.isNotEmpty ?? false)
            ? gpsResult.addressLine!
            : 'Lat: ${gpsResult.latitude!.toStringAsFixed(4)}, Lng: ${gpsResult.longitude!.toStringAsFixed(4)}';
        state = AsyncData(
          current.copyWith(
            latitude: gpsResult.latitude,
            longitude: gpsResult.longitude,
            selectedAddress: resolvedAddress,
            isLocating: false,
          ),
        );
        return resolvedAddress;
      }

      // Fallback to repository reverse geocoding using current map center
      final repo = ref.read(addressRepositoryProvider);
      final liveAddress = await repo.reverseGeocodeLocation(
        latitude: current.latitude,
        longitude: current.longitude,
      );
      final finalAddress =
          liveAddress.isNotEmpty ? liveAddress : current.selectedAddress;
      state = AsyncData(
        current.copyWith(
          selectedAddress: finalAddress,
          isLocating: false,
        ),
      );
      return finalAddress;
    } catch (_) {
      state = AsyncData(current.copyWith(isLocating: false));
      rethrow;
    }
  }

  /// Updates map pin coordinates after user pan/tap and reverse-geocodes address.
  Future<void> updateCoordinates(double latitude, double longitude) async {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(latitude: latitude, longitude: longitude),
    );

    try {
      final geocoded = await ref
          .read(locationServiceProvider)
          .reverseGeocode(latitude, longitude);
      final latest = state.valueOrNull;
      if (latest == null) return;
      if (geocoded.addressLine?.isNotEmpty ?? false) {
        state = AsyncData(
          latest.copyWith(selectedAddress: geocoded.addressLine),
        );
      }
    } catch (_) {
      // Keep coordinates updated even when reverse geocoding is offline
    }
  }

  /// Searches an address query, moving coordinates when geocoder resolves a match.
  Future<void> searchAddress(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedAddress: trimmed));

    try {
      final match =
          await ref.read(locationServiceProvider).searchAddress(trimmed);
      final latest = state.valueOrNull;
      if (latest != null && match != null && match.hasCoordinates) {
        state = AsyncData(
          latest.copyWith(
            latitude: match.latitude,
            longitude: match.longitude,
            selectedAddress: (match.addressLine?.isNotEmpty ?? false)
                ? match.addressLine
                : trimmed,
          ),
        );
      }
    } catch (_) {
      // Text address remains updated cleanly even offline
    }
  }

  /// Validates and prepares the structured address payload for saving.
  Future<Map<String, String>?> submitAddress() async {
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
