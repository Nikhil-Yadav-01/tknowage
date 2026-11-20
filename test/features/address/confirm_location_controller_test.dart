import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/features/address/data/repositories/address_repository_provider.dart';
import 'package:tknowage/features/address/data/repositories/mock_address_repository.dart';
import 'package:tknowage/features/address/presentation/providers/confirm_location_controller.dart';

void main() {
  group('ConfirmLocationController Tests', () {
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

    test('initial build with null address resolves with geocoded address',
        () async {
      final state =
          await container.read(confirmLocationControllerProvider(null).future);

      expect(state.selectedLabel, 'Home');
      expect(state.selectedAddress, contains('452 East 57th Street'));
      expect(state.isSatelliteView, false);
      expect(state.isSubmitting, false);
    });

    test('initial build with custom initial address preserves custom address',
        () async {
      final state = await container
          .read(confirmLocationControllerProvider('10 Downing Street').future);

      expect(state.selectedAddress, '10 Downing Street');
    });

    test('updateAddress mutates selectedAddress', () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      controller.updateAddress('742 Evergreen Terrace');
      final state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.selectedAddress, '742 Evergreen Terrace');
    });

    test('updateLabel mutates selectedLabel', () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      controller.updateLabel('Work');
      var state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.selectedLabel, 'Work');

      controller.updateLabel('Other');
      state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.selectedLabel, 'Other');
    });

    test('updateFlat, updateFloor, and updateLandmark mutate form fields',
        () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      controller.updateFlat('Apt 4B');
      controller.updateFloor('4th');
      controller.updateLandmark('Near Metro Station');

      final state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.flat, 'Apt 4B');
      expect(state.floor, '4th');
      expect(state.landmark, 'Near Metro Station');
      expect(state.isFlatValid, true);
    });

    test('toggleSatelliteView toggles view mode', () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      controller.toggleSatelliteView();
      var state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.isSatelliteView, true);

      controller.toggleSatelliteView();
      state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.isSatelliteView, false);
    });

    test('fetchLiveLocation updates selectedAddress and resets isLocating',
        () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      final liveAddr = await controller.fetchLiveLocation();
      expect(liveAddr, contains('Latitude: 40.7589'));
      expect(liveAddr, contains('Longitude: -73.9851'));

      final state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.selectedAddress, liveAddr);
      expect(state.isLocating, false);
    });

    test('submitAddress returns payload on valid fields', () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      controller.updateFlat('Flat 101');
      controller.updateFloor('1st Floor');
      controller.updateLandmark('Near Library');

      final payload = await controller.submitAddress();
      expect(payload, isNotNull);
      expect(payload!['flat'], 'Flat 101');
      expect(payload['floor'], '1st Floor');
      expect(payload['landmark'], 'Near Library');
      expect(payload['label'], 'Home');
    });

    test('submitAddress throws when flat is empty', () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      expect(
        () => controller.submitAddress(),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('refresh reloads provider state', () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      controller.updateLabel('Work');
      expect(
        container.read(confirmLocationControllerProvider(null)).value!.selectedLabel,
        'Work',
      );

      await controller.refresh();
      expect(
        container.read(confirmLocationControllerProvider(null)).value!.selectedLabel,
        'Home',
      );
    });
  });
}
