import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/location/location_service.dart';

void main() {
  group('LocationFetchResult Contract Tests', () {
    test('serviceDisabled reports zero fake coordinates and clear message', () {
      const result = LocationFetchResult(
        status: LocationFetchStatus.serviceDisabled,
        message: 'Device location is turned off.',
      );

      expect(result.isSuccess, isFalse);
      expect(result.hasCoordinates, isFalse);
      expect(result.latitude, isNull);
      expect(result.longitude, isNull);
      expect(result.city, isNull);
      expect(result.pincode, isNull);
    });

    test('partial reverse-geocoding explicitly tracks missingFields without faking', () {
      const result = LocationFetchResult(
        status: LocationFetchStatus.success,
        latitude: 28.6139,
        longitude: 77.2090,
        city: 'New Delhi',
        stateName: 'Delhi',
        pincode: null,
        missingFields: ['Pincode'],
        message: 'GPS coordinates captured, but Pincode could not be resolved.',
      );

      expect(result.isSuccess, isTrue);
      expect(result.hasCoordinates, isTrue);
      expect(result.missingFields, contains('Pincode'));
      expect(result.pincode, isNull);
    });
  });
}
