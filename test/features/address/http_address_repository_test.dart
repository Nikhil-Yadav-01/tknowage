import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/location/location_service.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/address/data/repositories/http_address_repository.dart';
import 'package:tknowage/features/address/domain/models/saved_address.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeAddressHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, _RouteResponder> _responders = {};

  void on(
    String pathSubstring, {
    int statusCode = 200,
    dynamic body,
  }) {
    _responders[pathSubstring] = (_) => ResponseBody.fromString(
          jsonEncode(body ?? {'statusCode': statusCode, 'data': []}),
          statusCode,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
  }

  void onError(
    String pathSubstring, {
    required int statusCode,
    dynamic body,
  }) {
    _responders[pathSubstring] = (options) {
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: statusCode,
          data: body ?? {'statusCode': statusCode, 'message': 'Server failure'},
        ),
        type: DioExceptionType.badResponse,
      );
    };
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    for (final entry in _responders.entries) {
      if (options.path.contains(entry.key)) {
        return entry.value(options);
      }
    }
    return ResponseBody.fromString(
      jsonEncode({'statusCode': 200, 'data': []}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeLocationService implements LocationService {
  @override
  Future<LocationFetchResult> fetchCurrentLocation() async =>
      const LocationFetchResult(status: LocationFetchStatus.coordinatesUnavailable);

  @override
  Future<LocationFetchResult> reverseGeocode(
    double latitude,
    double longitude,
  ) async =>
      LocationFetchResult(
        status: LocationFetchStatus.success,
        latitude: latitude,
        longitude: longitude,
        city: 'Bengaluru',
        stateName: 'Karnataka',
        pincode: '560034',
        addressLine: 'Koramangala, Bengaluru, Karnataka, 560034',
      );

  @override
  Future<LocationFetchResult?> searchAddress(String query) async => null;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

void main() {
  group('HttpAddressRepository Tests', () {
    late _FakeAddressHttpAdapter adapter;
    late ApiClient apiClient;
    late HttpAddressRepository repository;

    setUp(() {
      adapter = _FakeAddressHttpAdapter();
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;
      apiClient = ApiClient(dio);
      apiClient.setAuthToken('jwt_test_token');
      repository = HttpAddressRepository(
        apiClient,
        locationService: _FakeLocationService(),
        isGuestSession: () => false,
        currentCoordinatesProvider: () async => (12.9716, 77.6412),
      );
    });

    test('throws 401 ServerFailure when guest or missing auth token', () async {
      final guestRepo = HttpAddressRepository(
        apiClient,
        isGuestSession: () => true,
      );
      await expectLater(
        guestRepo.getSavedAddresses(),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );

      apiClient.clearAuthToken();
      await expectLater(
        repository.getSavedAddresses(),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('getSavedAddresses sorts default first and calculates distance',
        () async {
      adapter.on(
        ApiEndpoints.addressGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 11,
              'addressLine1': '42 MG Road',
              'addressLine2': 'Near Trinity Metro',
              'city': 'Bengaluru',
              'state': 'Karnataka',
              'postalCode': '560001',
              'country': 'India',
              'latitude': 12.9756,
              'longitude': 77.6066,
              'isDefault': false,
            },
            {
              'id': 22,
              'addressLine1': '100ft Road Indiranagar',
              'city': 'Bengaluru',
              'state': 'Karnataka',
              'postalCode': '560038',
              'country': 'India',
              'latitude': 12.9716,
              'longitude': 77.6412,
              'isDefault': true,
            },
          ],
        },
      );

      final list = await repository.getSavedAddresses();

      expect(list.length, 2);
      expect(list.first.id, '22');
      expect(list.first.isDefault, true);
      expect(list.first.primaryLine, '100ft Road Indiranagar');
      expect(list.first.distance, '0 m away');
      expect(list[1].id, '11');
      expect(list[1].distance, contains('km away'));
    });

    test('keeps street address as primaryLine for live GET /api/UserAddress/get shape without addressLine1',
        () async {
      adapter.on(
        ApiEndpoints.addressGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 4115,
              'addressId': 'a17abb13-f26d-4bf9-99ed-d7a1f804afa1',
              'address': '29, amar kunj',
              'city': 'agra4',
              'state': 'uttar Pradesh',
              'pincode': '282007',
              'country': 'india',
              'latitude': null,
              'longitude': null,
              'isDefault': true,
            },
          ],
        },
      );

      final list = await repository.getSavedAddresses();
      expect(list.length, 1);
      expect(list.first.primaryLine, '29, amar kunj');
      expect(list.first.formattedDetails, 'agra4, uttar Pradesh - 282007');
      expect(list.first.addressUuid, 'a17abb13-f26d-4bf9-99ed-d7a1f804afa1');
    });

    test('getSavedAddresses returns empty list on 404 no addresses found',
        () async {
      adapter.onError(
        ApiEndpoints.addressGet,
        statusCode: 404,
        body: {'statusCode': 404, 'message': 'No addresses found.'},
      );

      final list = await repository.getSavedAddresses();
      expect(list, isEmpty);
    });

    test('addAddress sends structured payload and re-fetches ID when omitted',
        () async {
      adapter.on(
        ApiEndpoints.addressAdd,
        body: {'statusCode': 200, 'message': 'Saved', 'data': {}},
      );
      adapter.on(
        ApiEndpoints.addressGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 55,
              'addressLine1': '12B Green Park',
              'city': 'New Delhi',
              'state': 'Delhi',
              'postalCode': '110016',
              'country': 'India',
              'latitude': 28.5597,
              'longitude': 77.2066,
              'isDefault': true,
            },
          ],
        },
      );

      final added = await repository.addAddress(
        const SavedAddress(
          id: '',
          title: '12B Green Park',
          address: '12B Green Park, New Delhi',
          distance: 'Distance unavailable',
          addressLine1: '12B Green Park',
          city: 'New Delhi',
          state: 'Delhi',
          postalCode: '110016',
          country: 'India',
          latitude: 28.5597,
          longitude: 77.2066,
          isDefault: true,
        ),
      );

      expect(added.id, '55');
      expect(added.city, 'New Delhi');
      expect(added.isDefault, true);

      final postReq = adapter.requests
          .firstWhere((r) => r.path.contains(ApiEndpoints.addressAdd));
      expect(postReq.data['addressLine1'], '12B Green Park');
      expect(postReq.data['postalCode'], '110016');
      expect(postReq.data['isDefault'], true);
    });

    test('updateAddress calls PUT with integer ID and structured fields',
        () async {
      adapter.on(
        ApiEndpoints.addressUpdate(22),
        body: {'statusCode': 200, 'data': {}},
      );

      final updated = await repository.updateAddress(
        const SavedAddress(
          id: '22',
          title: 'Updated Line 1',
          address: 'Updated Line 1, Mumbai',
          distance: 'Distance unavailable',
          addressLine1: 'Updated Line 1',
          city: 'Mumbai',
          state: 'Maharashtra',
          postalCode: '400001',
          country: 'India',
          isDefault: true,
        ),
      );

      expect(updated.id, '22');
      expect(updated.city, 'Mumbai');
      final putReq = adapter.requests
          .firstWhere((r) => r.method == 'PUT' && r.path.contains('/update/22'));
      expect(putReq.data['addressLine2'], '');
    });

    test('deleteAddress throws 501 ServerFailure when unsupported by backend',
        () async {
      await expectLater(
        repository.deleteAddress('22'),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 501),
        ),
      );
    });

    test('reverseGeocodeLocation delegates to LocationService safely',
        () async {
      final result = await repository.reverseGeocodeLocation(
        latitude: 12.9352,
        longitude: 77.6245,
      );
      expect(result, 'Koramangala, Bengaluru, Karnataka, 560034');
    });

    test('preserves live UUID addressId and address field alongside numeric id',
        () async {
      adapter.on(
        ApiEndpoints.addressGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 4094,
              'addressId': '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
              'address': 'Delhi, Delhi, 110085, india, 2',
              'city': 'Delhi',
              'state': 'Delhi',
              'pincode': '110085',
              'country': 'india',
              'isDefault': true,
            },
          ],
        },
      );

      final list = await repository.getSavedAddresses();

      expect(list.single.id, '4094');
      expect(list.single.addressUuid, '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad');
      expect(list.single.address, 'Delhi, Delhi, 110085, india, 2');
    });
  });
}
