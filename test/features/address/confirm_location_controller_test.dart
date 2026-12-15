import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/location/location_service.dart';
import 'package:tknowage/features/address/data/repositories/address_repository_provider.dart';
import 'package:tknowage/features/address/data/repositories/mock_address_repository.dart';
import 'package:tknowage/features/address/presentation/providers/confirm_location_controller.dart';

class _MockLocationService implements LocationService {
  LocationFetchResult liveResult = const LocationFetchResult(
    status: LocationFetchStatus.success,
    latitude: 12.9716,
    longitude: 77.5946,
    city: 'Bengaluru',
    stateName: 'Karnataka',
    pincode: '560001',
    addressLine: 'MG Road, Bengaluru, Karnataka',
  );

  bool failReverseGeocode = false;
  Future<LocationFetchResult> Function(double latitude, double longitude)?
      onReverseGeocode;

  @override
  Future<LocationFetchResult> fetchCurrentLocation() async => liveResult;

  @override
  Future<LocationFetchResult> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    if (onReverseGeocode != null) {
      return onReverseGeocode!(latitude, longitude);
    }
    if (failReverseGeocode) {
      return LocationFetchResult(
        status: LocationFetchStatus.coordinatesUnavailable,
        latitude: latitude,
        longitude: longitude,
      );
    }
    return LocationFetchResult(
      status: LocationFetchStatus.success,
      latitude: latitude,
      longitude: longitude,
      addressLine: 'Indiranagar, Bengaluru ($latitude, $longitude)',
    );
  }

  @override
  Future<LocationFetchResult?> searchAddress(String query) async {
    if (query.trim().isEmpty) return null;
    return LocationFetchResult(
      status: LocationFetchStatus.success,
      latitude: 19.0760,
      longitude: 72.8777,
      addressLine: '$query, Mumbai, Maharashtra',
    );
  }

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

void main() {
  group('ConfirmLocationController Tests', () {
    late MockAddressRepository repository;
    late _MockLocationService locationService;
    late ProviderContainer container;

    setUp(() {
      repository = MockAddressRepository();
      locationService = _MockLocationService();
      container = ProviderContainer(
        overrides: [
          addressRepositoryProvider.overrideWithValue(repository),
          locationServiceProvider.overrideWithValue(locationService),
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

    test('fetchLiveLocation updates coordinates, selectedAddress and resets isLocating',
        () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      final liveAddr = await controller.fetchLiveLocation();
      expect(liveAddr, 'MG Road, Bengaluru, Karnataka');

      final state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.selectedAddress, liveAddr);
      expect(state.latitude, 12.9716);
      expect(state.longitude, 77.5946);
      expect(state.isLocating, false);
    });

    test('updateCoordinates and searchAddress move map and resolve address',
        () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      await controller.updateCoordinates(13.0827, 80.2707);
      var state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.latitude, 13.0827);
      expect(state.longitude, 80.2707);
      expect(state.selectedAddress, contains('Indiranagar, Bengaluru'));

      await controller.searchAddress('Marine Drive');
      state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.latitude, 19.0760);
      expect(state.longitude, 72.8777);
      expect(state.selectedAddress, contains('Marine Drive'));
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

    test(
        'updateCoordinates replaces stale initial address with coordinate label when reverseGeocode fails',
        () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      controller.updateCity('Old City');
      controller.updatePostalCode('111111');
      locationService.failReverseGeocode = true;

      await controller.updateCoordinates(26.8467, 80.9462);
      final state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.latitude, 26.8467);
      expect(state.longitude, 80.9462);
      expect(state.selectedAddress, 'Selected location (26.8467, 80.9462)');
      expect(state.selectedAddress, isNot(contains('452 East 57th Street')));
      expect(state.city, isEmpty);
      expect(state.postalCode, isEmpty);
    });

    test('updateCoordinates ignores out-of-order delayed reverseGeocode results',
        () async {
      await container.read(confirmLocationControllerProvider(null).future);
      final controller =
          container.read(confirmLocationControllerProvider(null).notifier);

      final firstCompleter = Completer<LocationFetchResult>();
      final secondCompleter = Completer<LocationFetchResult>();
      int calls = 0;
      locationService.onReverseGeocode = (lat, lng) {
        calls++;
        return calls == 1 ? firstCompleter.future : secondCompleter.future;
      };

      final f1 = controller.updateCoordinates(28.6139, 77.2090);
      final f2 = controller.updateCoordinates(19.0760, 72.8777);

      secondCompleter.complete(
        const LocationFetchResult(
          status: LocationFetchStatus.success,
          latitude: 19.0760,
          longitude: 72.8777,
          city: 'Mumbai',
          pincode: '400001',
          addressLine: 'Colaba, Mumbai',
        ),
      );
      await f2;

      firstCompleter.complete(
        const LocationFetchResult(
          status: LocationFetchStatus.success,
          latitude: 28.6139,
          longitude: 77.2090,
          city: 'New Delhi',
          pincode: '110001',
          addressLine: 'Connaught Place, New Delhi',
        ),
      );
      await f1;

      final state = container.read(confirmLocationControllerProvider(null)).value!;
      expect(state.latitude, 19.0760);
      expect(state.longitude, 72.8777);
      expect(state.selectedAddress, 'Colaba, Mumbai');
      expect(state.city, 'Mumbai');
      expect(state.postalCode, '400001');
    });
  });
}
