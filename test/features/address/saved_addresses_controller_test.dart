import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/address/data/repositories/address_repository_provider.dart';
import 'package:tknowage/features/address/data/repositories/mock_address_repository.dart';
import 'package:tknowage/features/address/presentation/providers/saved_addresses_controller.dart';

void main() {
  group('SavedAddressesController Tests', () {
    late MockAddressRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = MockAddressRepository();
      container = ProviderContainer(
        overrides: [
          addressRepositoryProvider.overrideWithValue(repository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initial build resolves with default saved addresses', () async {
      final feed =
          await container.read(savedAddressesControllerProvider.future);

      expect(feed.addresses.length, 3);
      expect(feed.searchQuery, isEmpty);
      expect(feed.filteredAddresses.length, 3);
      expect(feed.isEmpty, false);
    });

    test('setSearchQuery filters addresses by title and address', () async {
      await container.read(savedAddressesControllerProvider.future);

      final controller =
          container.read(savedAddressesControllerProvider.notifier);

      controller.setSearchQuery('home');
      var state = container.read(savedAddressesControllerProvider).value!;
      expect(state.filteredAddresses.length, 1);
      expect(state.filteredAddresses.first.title, 'Home');

      controller.setSearchQuery('Horizon');
      state = container.read(savedAddressesControllerProvider).value!;
      expect(state.filteredAddresses.length, 1);
      expect(state.filteredAddresses.first.title, 'Home');

      controller.setSearchQuery('non-existent-place');
      state = container.read(savedAddressesControllerProvider).value!;
      expect(state.filteredAddresses, isEmpty);

      controller.setSearchQuery('');
      state = container.read(savedAddressesControllerProvider).value!;
      expect(state.filteredAddresses.length, 3);
    });

    test('addAddress appends to feed', () async {
      await container.read(savedAddressesControllerProvider.future);

      final controller =
          container.read(savedAddressesControllerProvider.notifier);

      final added = await controller.addAddress(
        title: 'Studio',
        address: '12 Art Lane, Soho',
      );

      expect(added, isNotNull);
      expect(added!.title, 'Studio');

      final state = container.read(savedAddressesControllerProvider).value!;
      expect(state.addresses.length, 4);
      expect(state.addresses.any((a) => a.title == 'Studio'), true);
    });

    test('updateAddress updates matching item in feed', () async {
      await container.read(savedAddressesControllerProvider.future);

      final controller =
          container.read(savedAddressesControllerProvider.notifier);

      final updated = await controller.updateAddress(
        id: 'addr-1',
        title: 'My Villa',
        address: 'Palm Grove',
      );

      expect(updated, isNotNull);
      expect(updated!.title, 'My Villa');

      final state = container.read(savedAddressesControllerProvider).value!;
      final found = state.addresses.firstWhere((a) => a.id == 'addr-1');
      expect(found.title, 'My Villa');
      expect(found.address, 'Palm Grove');
    });

    test('updateAddress clears addressLine2 when empty string is passed',
        () async {
      await container.read(savedAddressesControllerProvider.future);

      final controller =
          container.read(savedAddressesControllerProvider.notifier);

      final added = await controller.addAddress(
        title: 'Flat 2B',
        address: 'Flat 2B, Near Gate',
        addressLine1: 'Flat 2B',
        addressLine2: 'Near Gate',
      );
      expect(added, isNotNull);
      expect(added!.addressLine2, 'Near Gate');

      final updated = await controller.updateAddress(
        id: added.id,
        title: 'Flat 2B',
        address: 'Flat 2B',
        addressLine1: 'Flat 2B',
        addressLine2: '',
      );
      expect(updated, isNotNull);
      expect(updated!.addressLine2, '');
    });

    test('deleteAddress removes item from feed', () async {
      await container.read(savedAddressesControllerProvider.future);

      final controller =
          container.read(savedAddressesControllerProvider.notifier);

      final success = await controller.deleteAddress('addr-2');
      expect(success, true);

      final state = container.read(savedAddressesControllerProvider).value!;
      expect(state.addresses.length, 2);
      expect(state.addresses.any((a) => a.id == 'addr-2'), false);
    });

    test('addFromMap parses result map and adds structured address', () async {
      await container.read(savedAddressesControllerProvider.future);

      final controller =
          container.read(savedAddressesControllerProvider.notifier);

      final added = await controller.addFromMap({
        'flat': 'Apt 101',
        'floor': '10th Floor',
        'address': 'Sunset Blvd',
        'landmark': 'Near Park',
        'city': 'Mumbai',
        'state': 'Maharashtra',
        'postalCode': '400001',
        'country': 'India',
        'latitude': '19.076000',
        'longitude': '72.877700',
        'isDefault': 'true',
      });

      expect(added, isNotNull);
      expect(added!.primaryLine, 'Apt 101, 10th Floor, Sunset Blvd');
      expect(added.address, contains('Apt 101, 10th Floor, Sunset Blvd, Near Park'));
      expect(added.city, 'Mumbai');
      expect(added.postalCode, '400001');
      expect(added.latitude, 19.076);
      expect(added.isDefault, true);

      final state = container.read(savedAddressesControllerProvider).value!;
      expect(state.addresses.length, 4);
      expect(state.addresses.first.id, added.id);
    });

    test('refresh reloads saved addresses from repository', () async {
      await container.read(savedAddressesControllerProvider.future);

      final controller =
          container.read(savedAddressesControllerProvider.notifier);

      await controller.refresh();
      final refreshed =
          container.read(savedAddressesControllerProvider).value!;
      expect(refreshed.addresses.length, 3);
    });

    test('transitions to AsyncError when repository throws on build', () async {
      final errorRepo =
          MockAddressRepository(scenario: MockScenario.forceError);
      final errorContainer = ProviderContainer(
        overrides: [
          addressRepositoryProvider.overrideWithValue(errorRepo),
        ],
      );
      addTearDown(errorContainer.dispose);

      expect(
        () => errorContainer.read(savedAddressesControllerProvider.future),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
