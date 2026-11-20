import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_network_images.dart';
import '../../data/repositories/address_repository_provider.dart';
import '../../domain/models/saved_address.dart';
import '../../domain/models/saved_addresses_feed_data.dart';
import '../../domain/repositories/address_repository.dart';

export '../../domain/models/saved_address.dart';
export '../../domain/models/saved_addresses_feed_data.dart';

/// Riverpod controller managing saved addresses, search filtering, and CRUD operations.
class SavedAddressesController
    extends AutoDisposeAsyncNotifier<SavedAddressesFeedData> {
  AddressRepository get _repository => ref.read(addressRepositoryProvider);

  @override
  FutureOr<SavedAddressesFeedData> build() async {
    final addresses = await _repository.getSavedAddresses();
    return SavedAddressesFeedData(
      addresses: addresses,
      mapImageUrl: AppNetworkImages.mapSavedAddress,
    );
  }

  /// Updates the real-time search filter query.
  void setSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(current.copyWith(searchQuery: query.trim()));
  }

  /// Adds a new address to the user's saved list.
  Future<SavedAddress?> addAddress({
    required String title,
    required String address,
    String distance = 'Distance unavailable',
    AddressType type = AddressType.other,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return null;

    final newAddress = SavedAddress(
      id: 'addr-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      address: address.trim(),
      distance: distance,
      type: type,
    );

    try {
      final saved = await _repository.addAddress(newAddress);
      state = AsyncData(
        current.copyWith(
          addresses: [...current.addresses, saved],
        ),
      );
      return saved;
    } catch (_) {
      return null;
    }
  }

  /// Updates an existing address in the user's saved list.
  Future<SavedAddress?> updateAddress({
    required String id,
    required String title,
    required String address,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return null;

    final existingIndex = current.addresses.indexWhere((a) => a.id == id);
    if (existingIndex == -1) return null;

    final existing = current.addresses[existingIndex];
    final updated = existing.copyWith(
      title: title.trim(),
      address: address.trim(),
    );

    try {
      final saved = await _repository.updateAddress(updated);
      final updatedList = List<SavedAddress>.from(current.addresses);
      updatedList[existingIndex] = saved;
      state = AsyncData(current.copyWith(addresses: updatedList));
      return saved;
    } catch (_) {
      return null;
    }
  }

  /// Deletes an address from the user's saved list.
  Future<bool> deleteAddress(String id) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    try {
      await _repository.deleteAddress(id);
      final updatedList = current.addresses.where((a) => a.id != id).toList();
      state = AsyncData(current.copyWith(addresses: updatedList));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Converts a map callback result into a new saved address and persists it.
  Future<SavedAddress?> addFromMap(Map<String, String> result) async {
    final label = result['label'] ?? 'Other';
    final fullAddress = [
      result['flat'],
      result['floor'],
      result['address'],
      result['landmark'],
    ]
        .whereType<String>()
        .where((val) => val.trim().isNotEmpty)
        .join(', ');

    final type = AddressType.fromString(label);

    return addAddress(
      title: label,
      address: fullAddress.isNotEmpty ? fullAddress : 'Selected Map Location',
      type: type,
    );
  }

  /// Reloads saved addresses from the repository.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final addresses = await _repository.getSavedAddresses();
      final current = state.valueOrNull;
      return SavedAddressesFeedData(
        addresses: addresses,
        searchQuery: current?.searchQuery ?? '',
        mapImageUrl: AppNetworkImages.mapSavedAddress,
      );
    });
  }
}

/// Provider exposing [SavedAddressesController].
final savedAddressesControllerProvider = AutoDisposeAsyncNotifierProvider<
    SavedAddressesController, SavedAddressesFeedData>(
  SavedAddressesController.new,
);
