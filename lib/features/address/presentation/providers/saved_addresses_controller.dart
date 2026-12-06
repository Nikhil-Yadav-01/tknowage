import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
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

  /// Latest user-facing error message from a mutation (null when succeeded).
  String? lastErrorMessage;

  @override
  FutureOr<SavedAddressesFeedData> build() async {
    final addresses = await _repository.getSavedAddresses();
    return SavedAddressesFeedData(addresses: _sortDefaultFirst(addresses));
  }

  /// Updates the real-time search filter query.
  void setSearchQuery(String query) {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData(current.copyWith(searchQuery: query.trim()));
  }

  /// Adds a new address to the user's saved list.
  Future<SavedAddress?> addAddress({
    String title = '',
    String address = '',
    String distance = 'Distance unavailable',
    AddressType type = AddressType.other,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateName,
    String? postalCode,
    String? country,
    double? latitude,
    double? longitude,
    bool isDefault = false,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return null;
    lastErrorMessage = null;

    final resolvedLine1 = (addressLine1?.trim().isNotEmpty ?? false)
        ? addressLine1!.trim()
        : (title.trim().isNotEmpty ? title.trim() : address.trim());
    final resolvedDisplay = address.trim().isNotEmpty
        ? address.trim()
        : _composeDisplayAddress(
            addressLine1: resolvedLine1,
            addressLine2: addressLine2,
            city: city,
            stateName: stateName,
            postalCode: postalCode,
            country: country,
          );

    final newAddress = SavedAddress(
      id: '',
      title: title.trim().isNotEmpty ? title.trim() : resolvedLine1,
      address: resolvedDisplay,
      distance: distance,
      type: type,
      isDefault: isDefault,
      addressLine1: resolvedLine1,
      addressLine2: addressLine2?.trim().isNotEmpty == true
          ? addressLine2!.trim()
          : null,
      city: city?.trim().isNotEmpty == true ? city!.trim() : null,
      state: stateName?.trim().isNotEmpty == true ? stateName!.trim() : null,
      postalCode:
          postalCode?.trim().isNotEmpty == true ? postalCode!.trim() : null,
      country: country?.trim().isNotEmpty == true ? country!.trim() : null,
      latitude: latitude,
      longitude: longitude,
    );

    try {
      final saved = await _repository.addAddress(newAddress);
      final baseList = saved.isDefault
          ? current.addresses
              .map((item) => item.copyWith(isDefault: false))
              .toList()
          : List<SavedAddress>.from(current.addresses);
      state = AsyncData(
        current.copyWith(
          addresses: _sortDefaultFirst([...baseList, saved]),
        ),
      );
      return saved;
    } catch (e) {
      lastErrorMessage = AppFailure.from(e).message;
      return null;
    }
  }

  /// Updates an existing address in the user's saved list.
  Future<SavedAddress?> updateAddress({
    required String id,
    String? title,
    String? address,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateName,
    String? postalCode,
    String? country,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return null;
    lastErrorMessage = null;

    final existingIndex = current.addresses.indexWhere((a) => a.id == id);
    if (existingIndex == -1) return null;

    final existing = current.addresses[existingIndex];
    final nextLine1 = addressLine1?.trim() ?? existing.addressLine1;
    final nextLine2 = addressLine2?.trim() ?? existing.addressLine2;
    final nextCity = city?.trim() ?? existing.city;
    final nextState = stateName?.trim() ?? existing.state;
    final nextPostal = postalCode?.trim() ?? existing.postalCode;
    final nextCountry = country?.trim() ?? existing.country;
    final nextTitle = title?.trim().isNotEmpty == true
        ? title!.trim()
        : (nextLine1?.isNotEmpty == true ? nextLine1! : existing.title);
    final nextDisplay = address?.trim().isNotEmpty == true
        ? address!.trim()
        : _composeDisplayAddress(
            addressLine1: nextLine1,
            addressLine2: nextLine2,
            city: nextCity,
            stateName: nextState,
            postalCode: nextPostal,
            country: nextCountry,
          );

    final updated = existing.copyWith(
      title: nextTitle,
      address: nextDisplay.isNotEmpty ? nextDisplay : existing.address,
      addressLine1: nextLine1,
      addressLine2: nextLine2,
      city: nextCity,
      state: nextState,
      postalCode: nextPostal,
      country: nextCountry,
      latitude: latitude ?? existing.latitude,
      longitude: longitude ?? existing.longitude,
      isDefault: isDefault ?? existing.isDefault,
    );

    try {
      final saved = await _repository.updateAddress(updated);
      final updatedList = List<SavedAddress>.generate(
        current.addresses.length,
        (i) {
          if (i == existingIndex) return saved;
          final item = current.addresses[i];
          return saved.isDefault ? item.copyWith(isDefault: false) : item;
        },
      );
      state = AsyncData(
        current.copyWith(addresses: _sortDefaultFirst(updatedList)),
      );
      return saved;
    } catch (e) {
      lastErrorMessage = AppFailure.from(e).message;
      return null;
    }
  }

  /// Deletes an address from the user's saved list.
  Future<bool> deleteAddress(String id) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    lastErrorMessage = null;

    try {
      await _repository.deleteAddress(id);
      final updatedList = current.addresses.where((a) => a.id != id).toList();
      state = AsyncData(current.copyWith(addresses: updatedList));
      return true;
    } catch (e) {
      lastErrorMessage = AppFailure.from(e).message;
      return false;
    }
  }

  /// Converts a map callback result into a structured saved address and persists it.
  Future<SavedAddress?> addFromMap(Map<String, String> result) async {
    final flatFloor = [
      result['flat'],
      result['floor'],
    ]
        .whereType<String>()
        .where((val) => val.trim().isNotEmpty)
        .map((val) => val.trim())
        .join(', ');

    final streetAddress = (result['address'] ?? '').trim();
    final landmark = (result['landmark'] ?? '').trim();
    final line1 = flatFloor.isNotEmpty
        ? (streetAddress.isNotEmpty ? '$flatFloor, $streetAddress' : flatFloor)
        : (streetAddress.isNotEmpty ? streetAddress : 'Selected Map Location');
    final fullAddress = [
      flatFloor,
      streetAddress,
      landmark,
    ].where((val) => val.trim().isNotEmpty).join(', ');

    final lat = double.tryParse((result['latitude'] ?? '').trim());
    final lng = double.tryParse((result['longitude'] ?? '').trim());
    final isDefault = (result['isDefault'] ?? '').toLowerCase() == 'true';

    return addAddress(
      title: line1,
      address: fullAddress.isNotEmpty ? fullAddress : 'Selected Map Location',
      addressLine1: line1,
      addressLine2: landmark.isNotEmpty ? landmark : null,
      city: result['city'],
      stateName: result['state'],
      postalCode: result['postalCode'],
      country: result['country'],
      latitude: lat,
      longitude: lng,
      isDefault: isDefault,
    );
  }

  /// Reloads saved addresses from the repository.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final addresses = await _repository.getSavedAddresses();
      final current = state.valueOrNull;
      return SavedAddressesFeedData(
        addresses: _sortDefaultFirst(addresses),
        searchQuery: current?.searchQuery ?? '',
      );
    });
  }

  List<SavedAddress> _sortDefaultFirst(List<SavedAddress> items) {
    final copy = List<SavedAddress>.from(items);
    copy.sort((a, b) {
      if (a.isDefault == b.isDefault) return 0;
      return a.isDefault ? -1 : 1;
    });
    return copy;
  }

  String _composeDisplayAddress({
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? stateName,
    String? postalCode,
    String? country,
  }) {
    return [
      addressLine1,
      addressLine2,
      city,
      stateName,
      postalCode,
      country,
    ]
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .join(', ');
  }
}

/// Provider exposing [SavedAddressesController].
final savedAddressesControllerProvider = AutoDisposeAsyncNotifierProvider<
    SavedAddressesController, SavedAddressesFeedData>(
  SavedAddressesController.new,
);
