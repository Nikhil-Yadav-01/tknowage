import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/address/data/repositories/mock_address_repository.dart';
import 'package:tknowage/features/address/domain/models/saved_address.dart';

void main() {
  group('MockAddressRepository Tests', () {
    late MockAddressRepository repository;

    setUp(() {
      repository = MockAddressRepository();
    });

    test('getSavedAddresses returns default seed addresses', () async {
      final addresses = await repository.getSavedAddresses();

      expect(addresses.length, 3);
      expect(addresses[0].title, 'Home');
      expect(addresses[0].type, AddressType.home);
      expect(addresses[1].title, 'Work');
      expect(addresses[1].type, AddressType.work);
      expect(addresses[2].title, "Luna's Cafe");
    });

    test('addAddress appends a new address to the list', () async {
      const newAddress = SavedAddress(
        id: 'addr-custom',
        title: 'Gym',
        address: '55 Fitness Blvd, Downtown',
        distance: '1.5 km away',
        type: AddressType.other,
      );

      final added = await repository.addAddress(newAddress);
      expect(added.id, 'addr-custom');
      expect(added.title, 'Gym');

      final list = await repository.getSavedAddresses();
      expect(list.length, 4);
      expect(list.any((a) => a.id == 'addr-custom'), true);
    });

    test('updateAddress updates an existing address in place', () async {
      const updated = SavedAddress(
        id: 'addr-1',
        title: 'Sweet Home',
        address: '242 Blue Horizon Avenue, Penthouse',
        distance: '0.8 km away',
        type: AddressType.home,
      );

      final result = await repository.updateAddress(updated);
      expect(result.title, 'Sweet Home');

      final list = await repository.getSavedAddresses();
      final found = list.firstWhere((a) => a.id == 'addr-1');
      expect(found.title, 'Sweet Home');
      expect(found.address, contains('Penthouse'));
    });

    test('deleteAddress removes an address from the list', () async {
      await repository.deleteAddress('addr-2');

      final list = await repository.getSavedAddresses();
      expect(list.length, 2);
      expect(list.any((a) => a.id == 'addr-2'), false);
    });

    test('throws ServerFailure when shouldThrow or forceError is true',
        () async {
      final failing = MockAddressRepository(scenario: MockScenario.forceError);

      expect(
        () => failing.getSavedAddresses(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('returns empty list when returnEmpty or forceEmpty is true', () async {
      final empty = MockAddressRepository(scenario: MockScenario.forceEmpty);

      final addresses = await empty.getSavedAddresses();
      expect(addresses, isEmpty);
    });

    test('reverseGeocodeLocation returns default address when coords omitted',
        () async {
      final address = await repository.reverseGeocodeLocation();
      expect(address, contains('452 East 57th Street'));
    });

    test('reverseGeocodeLocation formats coords when provided', () async {
      final address = await repository.reverseGeocodeLocation(
        latitude: 12.9716,
        longitude: 77.5946,
      );
      expect(address, contains('Latitude: 12.9716'));
      expect(address, contains('Longitude: 77.5946'));
    });

    test('reverseGeocodeLocation handles error and empty scenarios', () async {
      final failing = MockAddressRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.reverseGeocodeLocation(),
        throwsA(isA<ServerFailure>()),
      );

      final empty = MockAddressRepository(scenario: MockScenario.forceEmpty);
      final res = await empty.reverseGeocodeLocation();
      expect(res, isEmpty);
    });

    test('validateAddressPayload passes on valid fields', () async {
      final valid = await repository.validateAddressPayload({
        'address': 'Main Street',
        'flat': '101',
      });
      expect(valid, true);
    });

    test('validateAddressPayload throws on missing required fields or error',
        () async {
      expect(
        () => repository.validateAddressPayload({'address': 'Main Street'}),
        throwsA(isA<ServerFailure>()),
      );

      final failing = MockAddressRepository(scenario: MockScenario.forceError);
      expect(
        () => failing.validateAddressPayload({
          'address': 'Main Street',
          'flat': '101',
        }),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
