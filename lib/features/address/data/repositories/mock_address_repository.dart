import 'dart:math';

import '../../../../core/constants/mock_scenario.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/models/saved_address.dart';
import '../../domain/repositories/address_repository.dart';

export '../../../../core/constants/mock_scenario.dart';

/// Mock implementation of [AddressRepository] for offline preview and automated testing.
class MockAddressRepository implements AddressRepository {
  final Duration simulatedDelay;
  final MockScenario scenario;
  final bool shouldThrow;
  final bool returnEmpty;

  MockAddressRepository({
    this.simulatedDelay = Duration.zero,
    this.scenario = MockScenario.normal,
    this.shouldThrow = false,
    this.returnEmpty = false,
  });

  static const List<SavedAddress> defaultAddresses = [
    SavedAddress(
      id: 'addr-1',
      title: 'Home',
      address: '242 Blue Horizon Avenue, Apt 4B, Cloud District, Metropolis',
      distance: '0.8 km away',
      type: AddressType.home,
      isDefault: true,
    ),
    SavedAddress(
      id: 'addr-2',
      title: 'Work',
      address: 'Tech Plaza, Building 7, Floor 12, Innovation Way, SV',
      distance: '12.4 km away',
      type: AddressType.work,
      isDefault: false,
    ),
    SavedAddress(
      id: 'addr-3',
      title: "Luna's Cafe",
      address: '108 Espresso Street, Corner of Latte Blvd, Riverside',
      distance: '3.2 km away',
      type: AddressType.other,
      isDefault: false,
    ),
  ];

  late final List<SavedAddress> _addresses = List.of(defaultAddresses);

  @override
  Future<List<SavedAddress>> getSavedAddresses() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to load saved addresses. Please check your connection.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return const [];
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching saved addresses.',
        );
      }
      if (randomVal < 0.40) {
        return const [];
      }
    }
    return List.unmodifiable(_addresses);
  }

  @override
  Future<SavedAddress> addAddress(SavedAddress address) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to save address. Please try again.');
    }

    final newAddress = address.id.isEmpty
        ? address.copyWith(id: 'addr-${DateTime.now().millisecondsSinceEpoch}')
        : address;

    _addresses.add(newAddress);
    return newAddress;
  }

  @override
  Future<SavedAddress> updateAddress(SavedAddress address) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to update address. Please try again.');
    }

    final index = _addresses.indexWhere((a) => a.id == address.id);
    if (index != -1) {
      _addresses[index] = address;
    } else {
      _addresses.add(address);
    }
    return address;
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Failed to delete address. Please try again.');
    }

    _addresses.removeWhere((a) => a.id == addressId);
  }

  @override
  Future<String> reverseGeocodeLocation({
    double? latitude,
    double? longitude,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure(
        'Unable to detect location. Please search manually.',
      );
    }
    if (returnEmpty || scenario == MockScenario.forceEmpty) {
      return '';
    }
    if (scenario == MockScenario.randomSimulation) {
      final double randomVal = Random().nextDouble();
      if (randomVal < 0.25) {
        throw const NetworkFailure(
          'Simulated connection error while fetching live coordinates.',
        );
      }
      if (randomVal < 0.40) {
        return '';
      }
    }
    if (latitude != null && longitude != null) {
      return 'Latitude: ${latitude.toStringAsFixed(4)}, Longitude: ${longitude.toStringAsFixed(4)} (Detected Location)';
    }
    return '452 East 57th Street, Manhattan, NY';
  }

  @override
  Future<bool> validateAddressPayload(Map<String, String> payload) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldThrow || scenario == MockScenario.forceError) {
      throw const ServerFailure('Validation service unavailable.');
    }
    final address = payload['address']?.trim() ?? '';
    final flat = payload['flat']?.trim() ?? '';
    if (address.isEmpty || flat.isEmpty) {
      throw const ServerFailure('Please fill in all required address fields.');
    }
    return true;
  }
}
