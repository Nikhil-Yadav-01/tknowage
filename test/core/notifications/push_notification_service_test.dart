import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/core/notifications/push_notification_service.dart';

class _SpyPushAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({'statusCode': 200, 'message': 'ok'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('registerToken and unregisterToken post exact token & platform payload',
      () async {
    final adapter = _SpyPushAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    final apiClient = ApiClient(dio)..setAuthToken('jwt_abc');
    final service = PushNotificationService(apiClient);

    await service.registerToken(tokenOverride: 'fcm_token_xyz');
    expect(adapter.requests.length, 1);
    expect(adapter.requests.first.method, 'POST');
    expect(adapter.requests.first.path, ApiEndpoints.pushRegisterToken);
    expect(adapter.requests.first.data, {
      'token': 'fcm_token_xyz',
      'platform': 'android',
    });

    await service.unregisterToken(tokenOverride: 'fcm_token_xyz');
    expect(adapter.requests.length, 2);
    expect(adapter.requests[1].method, 'POST');
    expect(adapter.requests[1].path, ApiEndpoints.pushUnregisterToken);
    expect(adapter.requests[1].data, {
      'token': 'fcm_token_xyz',
      'platform': 'android',
    });
  });

  test('skips token sync when user is not authenticated', () async {
    final adapter = _SpyPushAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    final apiClient = ApiClient(dio);
    final service = PushNotificationService(apiClient);

    await service.registerToken(tokenOverride: 'fcm_token_guest');
    await service.unregisterToken(tokenOverride: 'fcm_token_guest');
    expect(adapter.requests, isEmpty);
  });
}
