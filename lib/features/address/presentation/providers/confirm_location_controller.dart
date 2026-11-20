import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  /// Triggers a simulated live location fetch via GPS reverse geocoding.
  Future<String> fetchLiveLocation() async {
    final current = state.valueOrNull;
    if (current == null) return '';

    state = AsyncData(current.copyWith(isLocating: true));
    try {
      final repo = ref.read(addressRepositoryProvider);
      final liveAddress = await repo.reverseGeocodeLocation(
        latitude: 40.7589,
        longitude: -73.9851,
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
    } catch (e) {
      state = AsyncData(current.copyWith(isLocating: false));
      rethrow;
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
